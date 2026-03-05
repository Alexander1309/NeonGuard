import numpy as np
import pandas as pd
import re
from sklearn.preprocessing import StandardScaler

# 📥 Leer model_data.h
with open("model_data.h", "r") as f:
    content = f.read()

# 🧠 Extraer parámetros
input_size = int(re.search(r"#define INPUT_SIZE (\d+)", content).group(1))
output_size = int(re.search(r"#define OUTPUT_SIZE (\d+)", content).group(1))
hidden_sizes = [int(m.group(1)) for m in re.finditer(r"#define HIDDEN_SIZE_\d+ (\d+)", content)]

# 🧩 Extraer pesos
raw_data = re.search(r"model_data\[\] = \{([^}]+)\}", content, re.DOTALL).group(1)
flat_values = np.array([float(x.strip().replace('f', '')) for x in raw_data.split(",") if x.strip()])

# 🔄 Reconstruir pesos y biases
weights = []
biases = []

index = 0
layer_sizes = [input_size] + hidden_sizes + [output_size]
for i in range(len(layer_sizes) - 1):
    in_size = layer_sizes[i]
    out_size = layer_sizes[i + 1]
    w_size = in_size * out_size
    b_size = out_size
    w = flat_values[index:index + w_size].reshape(out_size, in_size)
    index += w_size
    b = flat_values[index:index + b_size]
    index += b_size
    weights.append(w)
    biases.append(b)

# 🔧 Activaciones
def relu(x):
    return np.maximum(0, x)

def softmax(z):
    e = np.exp(z - np.max(z))
    return e / np.sum(e)

# 📊 Cargar CSV para normalización realista
df = pd.read_csv("datos.csv")
scaler = StandardScaler()
scaler.fit(df[["FSR1", "FSR2", "FSR3", "FSR4", "Pulse", "SpO2"]].values)

# 🤖 Predicción con datos normalizados
def predict(features):
    x = scaler.transform([features])[0]
    for i in range(len(weights) - 1):
        x = relu(np.dot(weights[i], x) + biases[i])
    y = np.dot(weights[-1], x) + biases[-1]
    return softmax(y)

# 🧪 Casos de prueba simulados
test_cases = {
    "Normal": [1800, 1900, 2000, 2100, 75, 98],
    "Apnea leve": [1200, 1150, 1100, 1300, 90, 94],
    "Apnea obstructiva": [1600, 1700, 1800, 1900, 100, 89],
    "Hipoxia moderada": [700, 800, 750, 900, 75, 80],
    "SIDS": [0, 0, 0, 0, 0, 0]
}

labels = ["Normal", "Apnea leve", "Apnea obstructiva", "Hipoxia moderada", "SIDS"]

# 🔍 Evaluación
print("🔬 Evaluación del modelo EloquentTinyML con datos ADC a 10 Hz\n")
correct = 0
for expected, input_data in test_cases.items():
    probs = predict(input_data)
    pred_idx = int(np.argmax(probs))
    pred_label = labels[pred_idx]
    match = "✅" if pred_label == expected else "❌"
    if match == "✅":
        correct += 1
    print(f"{match} {expected}:")
    print(f"   Entrada: {input_data}")
    print(f"   → Predicción: {pred_label} (Prob: {probs[pred_idx]*100:.2f}%)\n")

print(f"🎯 Precisión total: {correct}/{len(test_cases)} ({correct/len(test_cases)*100:.1f}%)")
