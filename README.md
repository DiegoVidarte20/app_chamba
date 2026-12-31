# CHAMBA Pro

App de los técnicos de CHAMBA (la de los clientes es `app_cliente`). El diseño está
en Figma, archivo "Proyecto Chamba", página "🔧 Chamba Pro".

Por ahora todo es **simulado**: no hay API y la sesión vive en memoria.

## Estructura

```
lib/
  core/
    router/    rutas, sesión y barra inferior
    theme/     colores, textos y tema
    widgets/   piezas que usan varias pantallas
  features/
    auth/      una carpeta por sección, siempre con estas tres:
      domain/        modelos e interfaces, sin Flutter
      data/          repositorios (hoy simulados)
      presentation/  pantallas, providers y widgets propios
```

Para conectar la API de una sección se crea otro repositorio en `data/` y se
cambia en su provider. Las pantallas no se tocan.

## Vistas

- [x] Acceso: 01 Celular, 02 Código OTP
- [x] Registro: 03 Datos, 03b Distrito, 04 Identidad, 05 Oficio, 06 Examen, 07 SUNAT, 08 En revisión
- [x] Radar: 09 Radar, 10 Cotizar, 11 Precio fijo
- [x] Mis trabajos: 12 Mis trabajos, 13 Trabajo en campo, 13b Ampliar presupuesto
- [x] Ingresos: 14 Mis ingresos
- [x] Perfil: 15 Mi perfil, 15b Editar, 15c Documentos y SUNAT, 15d DNI y selfie, 15e CUL, 15f Cuenta

## Pendientes

- [ ] Los íconos `radar` y `trabajos` son aproximados: reemplazarlos por los de Figma.
- [ ] Registro: "Usar mi ubicación" solo avisa, falta el GPS.
- [ ] Registro: la selfie es una foto normal, falta la prueba de vida.
- [ ] Registro: falta el video "Las reglas del juego".
- [ ] Registro: el borrador se pierde al cerrar la app.
- [ ] Registro: validar con el contador los textos de SUNAT y del mandato.
- [ ] Radar: las solicitudes son de ejemplo y no llegan nuevas solas (con la API, por SignalR y push).
- [ ] Radar: las fotos del cliente son un recuadro de muestra.
- [ ] Mis trabajos: el cliente es simulado. Aprueba toda ampliación a los 2.5 s y nunca elige una oferta enviada.
- [ ] Mis trabajos: acepta cualquier código de llegada. El servidor debe compararlo con el que ve el cliente.
- [ ] Mis trabajos: se puede salir antes del día de la visita, para poder probar. Decidir la regla.
- [ ] Mis trabajos: falta qué hacer si el técnico no puede ir, o si el cliente no está.
- [ ] Mis trabajos: llamar necesita un número intermediario, igual que en la App Cliente.
- [ ] Ingresos: los números son de ejemplo. Los trabajos terminados se suman en el celular (`earnedNowProvider`); con la API se quita.
- [ ] Ingresos: falta descargar el resumen anual en PDF.
- [ ] Ingresos: decidir qué pasa si el técnico supera el límite de su categoría del Nuevo RUS.
- [ ] Perfil: agregar un oficio no pide evidencia ni examen. Decidir la regla.
- [ ] Perfil: el número de cuenta y el CCI deben viajar por HTTPS. La app solo conserva los 4 últimos dígitos.
- [ ] Perfil: los avisos son de ejemplo, faltan los reales (push).
- [ ] Los montos se calculan en el celular solo para mostrarlos: la API debe volver a calcularlos.
- [ ] La clave del usuario secundario SOL debe viajar por HTTPS y guardarse cifrada en el servidor.
- [ ] Abrir "Términos para técnicos" cuando exista el texto legal.
- [ ] Permiso de INTERNET en el manifest de Android al conectar la API.
- [x] Firma propia para el release de Android: se publica con GitHub Actions (Release APK).
