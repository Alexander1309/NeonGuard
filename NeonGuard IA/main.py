import pandas as pd
import numpy as np
from sklearn.preprocessing import StandardScaler
from sklearn.neural_network import MLPClassifier
from sklearn.pipeline import make_pipeline
import os
from datetime import datetime

# 📂 Ruta del archivo CSV con datos reales
csv_path = "datos.csv"
expected_cols = ["FSR1", "FSR2", "FSR3", "FSR4", "Pulse", "SpO2", "Output"]

# ✅ Verificar si existe el archivo CSV
if os.path.exists(csv_path):
    df = pd.read_csv(csv_path)
    if not all(col in df.columns for col in expected_cols):
        raise ValueError(f"❌ El archivo '{csv_path}' no contiene las columnas requeridas: {expected_cols}")
    print(f"📥 Se cargaron {len(df)} muestras desde '{csv_path}'")
else:
    df_empty = pd.DataFrame(columns=expected_cols)
    df_empty.to_csv(csv_path, index=False)
    raise FileNotFoundError(f"📁 Archivo '{csv_path}' creado. Por favor agrega tus datos y vuelve a ejecutar.")

# 🧪 Preparar datos
X = df[["FSR1", "FSR2", "FSR3", "FSR4", "Pulse", "SpO2"]].values
y = df["Output"].values

# ✅ Convertir etiquetas de float [0.0–1.0] a clases enteras [0–4]
y = (y * 4).astype(int)

# ➕ Aumentar con ruido leve
X_aug = np.vstack([
    X,
    X + 0.01 * np.random.randn(*X.shape),
    X - 0.01 * np.random.randn(*X.shape)
])
y_aug = np.hstack([y, y, y])

# 🚀 Entrenar modelo con múltiples capas densas
model = make_pipeline(
    StandardScaler(),
    MLPClassifier(hidden_layer_sizes=(32, 16, 8), activation="relu", max_iter=1500, random_state=42)
)
model.fit(X_aug, y_aug)

# 🎯 Evaluar
accuracy = model.score(X, y)
print(f"🔍 Precisión del modelo: {accuracy * 100:.2f}% con {len(df)} muestras originales.")

# 🧠 Exportar a archivo .h para EloquentTinyML
mlp = model.named_steps["mlpclassifier"]
weights = mlp.coefs_
biases = mlp.intercepts_

flat_weights = []
for i in range(len(weights)):
    flat_weights.extend(weights[i].T.flatten())
    flat_weights.extend(biases[i].flatten())

flat_weights = np.array(flat_weights)

# Parámetros del modelo
input_size = weights[0].shape[0]
hidden_sizes = [w.shape[1] for w in weights[:-1]]
output_size = weights[-1].shape[1]

# Crear string del array estilo C
c_array = ",\n    ".join([f"{x:.6f}f" for x in flat_weights])
c_code = f"""#define INPUT_SIZE {input_size}
#define HIDDEN_SIZE_1 {hidden_sizes[0]}
#define HIDDEN_SIZE_2 {hidden_sizes[1]}
#define HIDDEN_SIZE_3 {hidden_sizes[2]}
#define OUTPUT_SIZE {output_size}

float model_data[] = {{
    {c_array}
}};
"""

# 💾 Guardar archivo .h
with open("model_data.h", "w") as f:
    f.write(c_code)

# 📝 Historial
with open("entrenamiento_log.txt", "a") as log:
    log.write(f"{datetime.now()} - Datos: {len(df)} - Precisión: {accuracy*100:.2f}% - Capas: {hidden_sizes}\n")

print("✅ Archivo 'model_data.h' generado con éxito.")
