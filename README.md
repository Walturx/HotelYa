# HotelYa

Monorepo del proyecto **HotelYa**: aplicativo móvil (Flutter) + backend (Flask + SQLite).
Todo conectado por servicios REST — el móvil consume la API y el backend lee/escribe en SQLite.

## Estructura

```
HotelYa/
├── frontend/   App móvil en Flutter
└── backend/    API REST en Flask + SQLite
```

- **frontend/** — Arquitectura: `Pantalla → Cubit → Repository → Service (Dio) → REST`.
  Sesión persistida en local con sembast.
- **backend/** — Flask modular (`main/` core + `hotel_ya/` dominio), JWT, base de datos SQLite.

## Cómo correr el backend

```bash
cd backend
python -m venv .venv
# Windows: .venv\Scripts\activate   |  Linux/Mac: source .venv/bin/activate
pip install -r requirements.txt
python app.py            # corre en http://0.0.0.0:5000
```

## Cómo correr el frontend

```bash
cd frontend
flutter pub get
flutter run
```

> La URL del backend está en `frontend/lib/configs/api_client.dart`.
> Para el emulador de Android usa `http://10.0.2.2:5000` (10.0.2.2 = localhost de la PC).

## Stack

| Capa | Tecnologías |
|------|-------------|
| Móvil | Flutter · flutter_bloc (Cubits) · Dio · sembast |
| Backend | Flask · flask_jwt_extended · SQLAlchemy · SQLite |
