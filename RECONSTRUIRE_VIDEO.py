from pathlib import Path
import hashlib

p = Path(__file__).parent / "03_Apercus/GF_Birch_01/GF_Birch_01_Vent.mp4"
parts = sorted(p.parent.glob(p.name + ".part[0-9][0-9][0-9]"))
if len(parts) != 2:
    raise SystemExit("Les deux parties sont nécessaires.")
data = b"".join(part.read_bytes() for part in parts)
if hashlib.sha256(data).hexdigest() != "6090ddf6e31b7b2df5c82ef54bbce43cc5acbf45abf9767cd9f86d607848f9cd":
    raise SystemExit("La vérification SHA256 a échoué.")
p.write_bytes(data)
print("Vidéo reconstruite :", p)
