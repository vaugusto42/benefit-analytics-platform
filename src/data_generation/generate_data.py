from pathlib import Path
from uuid import uuid4

import numpy as np
import pandas as pd
from faker import Faker


SEED = 42

np.random.seed(SEED)
fake = Faker("pt_BR")
Faker.seed(SEED)

OUTPUT_DIR = Path("data/raw")
OUTPUT_DIR.mkdir(parents=True, exist_ok=True)


CATEGORIES = [
    "education",
    "fitness",
    "food",
    "travel",
    "entertainment",
    "shopping",
]

CLIENT_AFFINITIES = {
    "CL001": {
        "education": 0.90,
        "fitness": 0.75,
        "food": 0.60,
        "travel": 0.35,
        "entertainment": 0.55,
        "shopping": 0.40,
    },
    "CL002": {
        "education": 0.45,
        "fitness": 0.55,
        "food": 0.80,
        "travel": 0.85,
        "entertainment": 0.70,
        "shopping": 0.65,
    },
    "CL003": {
        "education": 0.30,
        "fitness": 0.50,
        "food": 0.85,
        "travel": 0.50,
        "entertainment": 0.60,
        "shopping": 0.90,
    },
}


def generate_clients():
    return pd.DataFrame(
        [
            {
                "client_id": "CL001",
                "client_name": "MedNova Education",
                "industry": "education",
                "region": "Brazil",
                "contract_start_date": "2025-01-01",
            },
            {
                "client_id": "CL002",
                "client_name": "Nexa Finance",
                "industry": "financial_services",
                "region": "Brazil",
                "contract_start_date": "2025-03-01",
            },
            {
                "client_id": "CL003",
                "client_name": "Urban Retail Group",
                "industry": "retail",
                "region": "Brazil",
                "contract_start_date": "2025-02-15",
            },
        ]
    )


def generate_users(n_users=3000):
    client_ids = np.random.choice(
        ["CL001", "CL002", "CL003"],
        size=n_users,
        p=[0.40, 0.30, 0.30],
    )

    age_ranges = np.random.choice(
        ["18-24", "25-34", "35-44", "45+"],
        size=n_users,
        p=[0.25, 0.40, 0.23, 0.12],
    )

    states = np.random.choice(
        ["SP", "RJ", "MG", "PR", "RS", "BA"],
        size=n_users,
        p=[0.40, 0.15, 0.15, 0.10, 0.10, 0.10],
    )

    segments = np.random.choice(
        ["new", "active", "high_engagement", "low_engagement"],
        size=n_users,
        p=[0.20, 0.45, 0.20, 0.15],
    )

    users = []

    for i in range(n_users):
        users.append(
            {
                "user_id": f"U{i + 1:05d}",
                "client_id": client_ids[i],
                "age_range": age_ranges[i],
                "state": states[i],
                "user_segment": segments[i],
                "created_at": fake.date_between(
                    start_date="-2y",
                    end_date="today",
                ),
            }
        )

    return pd.DataFrame(users)


def generate_partners():
    partner_names = [
        ("StudyPro", "education"),
        ("MedCourses", "education"),
        ("FitPlus", "fitness"),
        ("GymNow", "fitness"),
        ("MegaFood", "food"),
        ("TasteClub", "food"),
        ("TravelGo", "travel"),
        ("FlyMore", "travel"),
        ("CineMax", "entertainment"),
        ("PlayHub", "entertainment"),
        ("ShopSmart", "shopping"),
        ("BuyNow", "shopping"),
        ("BookLab", "education"),
        ("HealthyLife", "fitness"),
        ("FoodBox", "food"),
    ]

    rows = []

    for i, (name, category) in enumerate(partner_names, start=1):
        rows.append(
            {
                "partner_id": f"P{i:03d}",
                "partner_name": name,
                "category": category,
                "coverage": np.random.choice(
                    ["national", "southeast", "south"],
                    p=[0.65, 0.25, 0.10],
                ),
                "partner_since": fake.date_between(
                    start_date="-3y",
                    end_date="-3m",
                ),
            }
        )

    return pd.DataFrame(rows)


def generate_benefits(partners):
    benefits = []
    benefit_number = 1

    for _, partner in partners.iterrows():
        for _ in range(2):
            discount = np.random.choice(
                [10, 15, 20, 25, 30, 40],
                p=[0.10, 0.15, 0.25, 0.20, 0.20, 0.10],
            )

            benefits.append(
                {
                    "benefit_id": f"B{benefit_number:03d}",
                    "partner_id": partner["partner_id"],
                    "benefit_name": (
                        f"{discount}% off at {partner['partner_name']}"
                    ),
                    "category": partner["category"],
                    "discount_pct": discount,
                    "coverage": partner["coverage"],
                    "valid_from": "2026-01-01",
                    "valid_to": "2026-12-31",
                }
            )

            benefit_number += 1

    return pd.DataFrame(benefits)


def probability(value):
    return max(0.01, min(float(value), 0.95))


def generate_behavior(users, benefits):
    events = []
    transactions = []

    start_date = pd.Timestamp("2026-06-01")
    end_date = pd.Timestamp("2026-08-11")

    total_seconds = int((end_date - start_date).total_seconds())

    for _, user in users.iterrows():

        segment_multiplier = {
            "new": 0.80,
            "active": 1.00,
            "high_engagement": 1.30,
            "low_engagement": 0.55,
        }[user["user_segment"]]

        # Each user sees only a sample of the catalogue
        user_benefits = benefits.sample(
            n=np.random.randint(8, 18),
            replace=False,
        )

        for _, benefit in user_benefits.iterrows():

            affinity = CLIENT_AFFINITIES[
                user["client_id"]
            ][benefit["category"]]

            impression_probability = probability(
                0.55 * segment_multiplier
            )

            if np.random.random() > impression_probability:
                continue

            event_time = start_date + pd.to_timedelta(
                np.random.randint(0, total_seconds),
                unit="s",
            )

            session_id = str(uuid4())

            channel = np.random.choice(
                ["app", "web", "email", "push", "sms"],
                p=[0.35, 0.25, 0.15, 0.20, 0.05],
            )

            def add_event(event_type, timestamp):
                events.append(
                    {
                        "event_id": str(uuid4()),
                        "user_id": user["user_id"],
                        "benefit_id": benefit["benefit_id"],
                        "event_type": event_type,
                        "event_timestamp": timestamp,
                        "session_id": session_id,
                        "channel": channel,
                    }
                )

            add_event(
                "benefit_impression",
                event_time,
            )

            view_probability = probability(
                0.25
                + affinity * 0.35
                + benefit["discount_pct"] / 200
            )

            if np.random.random() > view_probability:
                continue

            event_time += pd.Timedelta(
                seconds=np.random.randint(5, 60)
            )

            add_event("benefit_view", event_time)

            click_probability = probability(
                0.15
                + affinity * 0.40
                + benefit["discount_pct"] / 250
            )

            if np.random.random() > click_probability:
                continue

            event_time += pd.Timedelta(
                seconds=np.random.randint(5, 90)
            )

            add_event("benefit_click", event_time)

            coupon_probability = probability(
                0.10 + affinity * 0.40
            )

            if np.random.random() > coupon_probability:
                continue

            event_time += pd.Timedelta(
                minutes=np.random.randint(1, 30)
            )

            add_event(
                "coupon_generated",
                event_time,
            )

            redemption_probability = probability(
                0.10
                + affinity * 0.50
                + benefit["discount_pct"] / 300
            )

            # Intentional phenomenon:
            # MegaFood attracts clicks but has weak redemption.
            partner_id = benefit["partner_id"]

            if partner_id == "P005":
                redemption_probability *= 0.35

            if np.random.random() > redemption_probability:
                continue

            event_time += pd.Timedelta(
                hours=np.random.randint(1, 72)
            )

            add_event(
                "coupon_redeemed",
                event_time,
            )

            gross_amount = round(
                np.random.uniform(40, 500),
                2,
            )

            discount_amount = round(
                gross_amount
                * benefit["discount_pct"]
                / 100,
                2,
            )

            net_amount = round(
                gross_amount - discount_amount,
                2,
            )

            transactions.append(
                {
                    "transaction_id": str(uuid4()),
                    "user_id": user["user_id"],
                    "benefit_id": benefit["benefit_id"],
                    "partner_id": partner_id,
                    "transaction_timestamp": event_time,
                    "gross_amount": gross_amount,
                    "discount_amount": discount_amount,
                    "net_amount": net_amount,
                }
            )

    return (
        pd.DataFrame(events),
        pd.DataFrame(transactions),
    )


def save_dataframe(df, name):
    path = OUTPUT_DIR / f"{name}.csv"

    df.to_csv(
        path,
        index=False,
    )

    print(
        f"{name}: "
        f"{len(df):,} rows → {path}"
    )


def main():
    print("Generating synthetic data...\n")

    clients = generate_clients()
    users = generate_users()
    partners = generate_partners()
    benefits = generate_benefits(partners)

    events, transactions = generate_behavior(
        users,
        benefits,
    )

    save_dataframe(clients, "clients")
    save_dataframe(users, "users")
    save_dataframe(partners, "partners")
    save_dataframe(benefits, "benefits")
    save_dataframe(events, "events")
    save_dataframe(
        transactions,
        "transactions",
    )

    print("\nGeneration completed.")


if __name__ == "__main__":
    main()