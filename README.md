
# Dashboard de Administración — Clínica San Agustín (Starter)

Este paquete te da **un punto de partida** para conectar tu **app iOS** con un **dashboard web** y un **backend** (Supabase).
Incluye:
- **SQL de esquema** (`supabase/schema.sql`) con tablas: usuarios, pacientes, check‑ins, citas, alertas.
- **RLS** (Row‑Level Security) y políticas base.
- **Dashboard web ligero** (`admin/`) en HTML + JS con `@supabase/supabase-js` (desde CDN) para listar usuarios y check‑ins, ver detalle de paciente y confirmar citas.
- **Snippets iOS (UIKit)** (`ios/Networking.swift`) para enviar **check‑ins** y **solicitudes de cita** a Supabase vía REST.

> Puedes abrir `admin/index.html` en un servidor estático (o VS Code Live Server) y configurar tus claves de Supabase en `admin/config.js`.

---

## 1) Pre‑requisitos
- Cuenta en **Supabase** → crea un **proyecto**.
- Copia:
  - **Project URL** (por ejemplo `https://xyzcompany.supabase.co`)
  - **Anon Key** (para el dashboard/cliente web)
  - **Service Role Key** (solo lado servidor si usas Edge Functions; en este starter no se expone).

---

## 2) Instala el esquema
1. Abre el **SQL editor** de Supabase.
2. Pega el contenido de `supabase/schema.sql` y ejecútalo.
3. Verás tablas: `users_profile`, `therapists`, `patients`, `checkins`, `appointments`, `alerts`.

> Las políticas RLS permiten que cada usuario solo vea **sus propios check‑ins**. El dashboard usa un **canal de servicio** simple (mediante `auth.admin` *si lo prefieres*); en este starter usamos **Anon Key** pero solo lectura de listas. Para acciones administrativas reales, considera **Supabase Edge Functions** con Service Role Key.

---

## 3) Configura el dashboard web
1. Edita `admin/config.js`:
   ```js
   window.__SUPABASE_URL__ = "https://TU-PROJECT.supabase.co";
   window.__SUPABASE_ANON_KEY__ = "TU-ANON-KEY";
   ```
2. Abre `admin/index.html` con un servidor (Live Server) o sube el folder a tu hosting interno.

### Páginas incluidas
- `index.html`: Lista de **usuarios** y **últimos check‑ins**. Buscador simple.
- `patient.html?id=...`: Vista de **paciente** (datos, check‑ins, citas, alertas) y acciones rápidas.

---

## 4) Conexión desde iOS (UIKit)
En `ios/Networking.swift` tienes funciones para:
- `postCheckIn(...)` → guarda un check‑in.
- `requestAppointment(...)` → crea una solicitud de cita.

Configura:
```swift
SupabaseConfig.projectURL = URL(string: "https://TU-PROJECT.supabase.co")!
SupabaseConfig.anonKey = "TU-ANON-KEY"
```

---

## 5) Notificaciones y alertas (siguiente paso)
- Usa **Supabase Realtime** o **cron/Edge Functions** para generar **alertas** cuando un check‑in cumpla reglas (craving≥8, ánimo≤2, etc.).
- Puedes integrar **FCM** desde el app iOS/Android y gatillar notificaciones desde el dashboard (Edge Function).

---

## 6) Seguridad
- Mantén **RLS** activado siempre.
- Para acciones administrativas sensibles (aprobar cita, editar diagnóstico, ver PHI), usa **Edge Functions** con **Service Role Key** y **JWT** con rol `service`.

---

## 7) Roadmap sugerido
- Autenticación al dashboard (Auth de Supabase + RLS por rol `therapist/admin`).
- Filtros por **terapeuta asignado**.
- Exportaciones CSV, y tablero de **riesgo** (rojo/ámbar).
- Auditoría de acciones (tabla `audit_logs`).

---

© 2025-09-25 – Starter técnico.
