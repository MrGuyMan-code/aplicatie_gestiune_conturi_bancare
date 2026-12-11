import numpy as np
import pandas as pd
from sklearn.linear_model import LinearRegression

# ============================================================
# DATE SIMULATE (ca și cum ar fi rezultatul interogărilor SQL)
# ============================================================
# Structura: account_id -> listă de numărători lunare (ultimele 12 luni)
# Am ales conturi cu comportamente diferite:
# - 1: foarte activ (peste 50/lună)
# - 2: activ (10-50/lună)
# - 3: moderat (1-10/lună)
# - 4: inactiv (0 tranzacții)
# - 5: sezonier (variază)
# - 6: în creștere (trend ascendent)

raw_data = {
    1: [60, 65, 70, 75, 80, 85, 90, 95, 100, 105, 110, 115],   # foarte activ, creștere
    2: [20, 25, 30, 35, 40, 45, 50, 55, 60, 65, 70, 75],      # activ, creștere
    3: [5, 4, 6, 5, 4, 6, 5, 4, 6, 5, 4, 6],                  # moderat, stabil
    4: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],                  # inactiv
    5: [10, 30, 50, 20, 10, 40, 60, 30, 10, 50, 70, 40],       # sezonier
    6: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12],               # creștere lentă
}

# ============================================================
# FUNCȚII
# ============================================================
def decide_interval(predicted):
    """Traduce predicția într-un interval de snapshot."""
    if predicted > 50:
        return 'SĂPTĂMÂNAL', 'foarte activ'
    elif predicted >= 10:
        return 'LUNAR', 'activ'
    elif predicted > 0:
        return 'TRIMESTRIAL', 'moderat'
    else:
        return 'ANUAL', 'inactiv'

def analyze_account(account_id, monthly_counts):
    """Antrenează regresia liniară și prezice luna următoare."""
    if len(monthly_counts) < 3:
        return {
            'account_id': account_id,
            'predictie': 0.0,
            'interval': 'ANUAL',
            'categorie': 'date insuficiente'
        }

    X = np.arange(len(monthly_counts)).reshape(-1, 1)
    y = np.array(monthly_counts)

    model = LinearRegression()
    model.fit(X, y)

    next_index = len(monthly_counts)
    predicted = model.predict([[next_index]])[0]
    predicted = max(0, predicted)  # nu permitem valori negative

    interval, categorie = decide_interval(predicted)

    return {
        'account_id': account_id,
        'predictie': round(predicted, 2),
        'interval': interval,
        'categorie': categorie
    }

# ============================================================
# MAIN
# ============================================================
def main():
    print("=" * 70)
    print("SIMULARE SNAPSHOT ADAPTIV CU MACHINE LEARNING (scikit-learn)")
    print("=" * 70)

    print("\n[1] Datele de intrare (număr tranzacții pe ultimele 12 luni):")
    print("-" * 70)
    for acc, counts in raw_data.items():
        print(f"    Cont {acc}: {counts}")

    print("\n[2] Antrenăm modelul de regresie liniară pentru fiecare cont...")
    results = [analyze_account(acc, counts) for acc, counts in raw_data.items()]

    print("\n[3] Rezultate predicții:")
    print("-" * 70)
    print(f"{'Cont':<8} {'Predicție/lună':<18} {'Interval snapshot':<20} {'Categorie':<15}")
    print("-" * 70)
    for r in results:
        print(f"{r['account_id']:<8} {r['predictie']:<18} {r['interval']:<20} {r['categorie']:<15}")

    print("\n[4] Sumar pe intervale:")
    summary = {}
    for r in results:
        summary[r['interval']] = summary.get(r['interval'], 0) + 1
    for interval, count in summary.items():
        print(f"    {interval:<15}: {count} conturi")

    print("\n[5] Simulare economie de snapshot-uri (față de zilnic):")
    total = len(results)
    daily = total * 365
    adaptive = 0
    for r in results:
        if r['interval'] == 'SĂPTĂMÂNAL':
            adaptive += 52
        elif r['interval'] == 'LUNAR':
            adaptive += 12
        elif r['interval'] == 'TRIMESTRIAL':
            adaptive += 4
        else:
            adaptive += 1
    reduction = (1 - adaptive / daily) * 100 if daily > 0 else 0
    print(f"    Snapshot-uri zilnice: {daily}")
    print(f"    Snapshot-uri adaptive: {adaptive}")
    print(f"    Reducere: {reduction:.1f}%")

    print("\n" + "=" * 70)
    print("SIMULARE COMPLETĂ")
    print("=" * 70)

if __name__ == "__main__":
    main()
