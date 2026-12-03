"""Generate synthetic multi-entity financial/operational data as CSV seeds.

All data is fabricated. Nothing here is derived from any real organization.
Deliberately injects data-quality problems (price variances, missing receipts,
duplicate invoices, orphan keys) so the validation layer has something to catch.
"""
import argparse
from pathlib import Path

import numpy as np
import pandas as pd


def build(seed: int, n_invoices: int, out: Path) -> None:
    rng = np.random.default_rng(seed)
    out.mkdir(parents=True, exist_ok=True)

    entities = pd.DataFrame({
        "entity_id": [f"E{i:02d}" for i in range(1, 9)],
        "entity_name": [f"Regional Coalition {c}" for c in "ABCDEFGH"],
        "region": ["North", "North", "Central", "Central", "South", "South", "Panhandle", "Panhandle"],
        "funding_source": ["State", "Federal", "State", "Federal", "State", "Federal", "State", "Federal"],
    })

    n_vendors = 40
    vendors = pd.DataFrame({
        "vendor_id": [f"V{i:03d}" for i in range(1, n_vendors + 1)],
        "vendor_name": [f"Vendor {i:03d} LLC" for i in range(1, n_vendors + 1)],
        "vendor_category": rng.choice(["Software", "Clinical Supplies", "Consulting", "Facilities", "Training"], n_vendors),
        "payment_terms_days": rng.choice([15, 30, 45], n_vendors),
        "is_active": rng.choice([True, False], n_vendors, p=[0.9, 0.1]),
    })

    # Purchase orders -> receipts -> invoices (three-way match)
    dates = pd.to_datetime("2025-01-01") + pd.to_timedelta(rng.integers(0, 540, n_invoices), unit="D")
    po_amount = np.round(rng.gamma(4.0, 1500, n_invoices), 2)
    pos = pd.DataFrame({
        "po_id": [f"PO{i:06d}" for i in range(1, n_invoices + 1)],
        "entity_id": rng.choice(entities.entity_id, n_invoices),
        "vendor_id": rng.choice(vendors.vendor_id, n_invoices),
        "po_date": dates.date,
        "po_amount": po_amount,
    })

    has_receipt = rng.random(n_invoices) > 0.04  # 4% never received
    receipts = pos.loc[has_receipt, ["po_id"]].copy()
    receipts["receipt_id"] = [f"RC{i:06d}" for i in range(1, len(receipts) + 1)]
    recv_frac = np.where(rng.random(len(receipts)) > 0.06, 1.0, rng.uniform(0.5, 0.95, len(receipts)))
    receipts["received_amount"] = np.round(pos.set_index("po_id").loc[receipts.po_id, "po_amount"].to_numpy() * recv_frac, 2)
    receipts["receipt_date"] = (pd.to_datetime(pos.set_index("po_id").loc[receipts.po_id, "po_date"].to_numpy())
                                + pd.to_timedelta(rng.integers(3, 30, len(receipts)), unit="D")).date

    var = np.where(rng.random(n_invoices) > 0.07, 1.0, rng.uniform(1.03, 1.25, n_invoices))
    invoices = pd.DataFrame({
        "invoice_id": [f"INV{i:06d}" for i in range(1, n_invoices + 1)],
        "po_id": pos.po_id,
        "entity_id": pos.entity_id,
        "vendor_id": pos.vendor_id,
        "invoice_date": (pd.to_datetime(pos.po_date) + pd.to_timedelta(rng.integers(10, 60, n_invoices), unit="D")).dt.date,
        "invoice_amount": np.round(po_amount * var, 2),
        "updated_at": (pd.to_datetime(pos.po_date) + pd.to_timedelta(rng.integers(60, 90, n_invoices), unit="D")).dt.strftime("%Y-%m-%d %H:%M:%S"),
    })
    # inject duplicates (same invoice number reissued) and one orphan vendor
    dupes = invoices.sample(6, random_state=seed).copy()
    dupes["updated_at"] = "2026-01-01 00:00:00"
    invoices = pd.concat([invoices, dupes], ignore_index=True)

    paid = invoices.drop_duplicates("invoice_id").sample(frac=0.85, random_state=seed)
    payments = pd.DataFrame({
        "payment_id": [f"PAY{i:06d}" for i in range(1, len(paid) + 1)],
        "invoice_id": paid.invoice_id.to_numpy(),
        "payment_date": (pd.to_datetime(paid.invoice_date) + pd.to_timedelta(rng.integers(10, 60, len(paid)), unit="D")).dt.date,
        "paid_amount": paid.invoice_amount.to_numpy(),
        "payment_method": rng.choice(["ACH", "Check", "Wire"], len(paid), p=[0.7, 0.2, 0.1]),
    })

    n_claims = n_invoices * 3
    cdates = pd.to_datetime("2025-01-01") + pd.to_timedelta(rng.integers(0, 540, n_claims), unit="D")
    claims = pd.DataFrame({
        "claim_id": [f"CLM{i:07d}" for i in range(1, n_claims + 1)],
        "entity_id": rng.choice(entities.entity_id, n_claims),
        "service_date": cdates.date,
        "claim_status": rng.choice(["PAID", "PENDING", "DENIED", "ADJUSTED"], n_claims, p=[0.72, 0.15, 0.08, 0.05]),
        "billed_amount": np.round(rng.gamma(2.0, 140, n_claims), 2),
        "program_code": rng.choice(["PRENATAL", "POSTPARTUM", "INFANT", "CARE_COORD"], n_claims),
        "updated_at": (cdates + pd.to_timedelta(rng.integers(1, 45, n_claims), unit="D")).strftime("%Y-%m-%d %H:%M:%S"),
    })
    claims["paid_amount"] = np.where(claims.claim_status.isin(["PAID", "ADJUSTED"]),
                                     np.round(claims.billed_amount * rng.uniform(0.7, 1.0, n_claims), 2), 0.0)
    claims.loc[claims.sample(5, random_state=seed).index, "entity_id"] = "E99"  # orphan keys

    for name, df in dict(raw_entities=entities, raw_vendors=vendors, raw_purchase_orders=pos,
                         raw_receipts=receipts, raw_invoices=invoices, raw_payments=payments,
                         raw_claims=claims).items():
        df.to_csv(out / f"{name}.csv", index=False)
        print(f"{name}: {len(df):,} rows")


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("--seed", type=int, default=42)
    p.add_argument("--invoices", type=int, default=1500)
    p.add_argument("--out", type=Path, default=Path(__file__).resolve().parents[1] / "dbt" / "seeds")
    a = p.parse_args()
    build(a.seed, a.invoices, a.out)
