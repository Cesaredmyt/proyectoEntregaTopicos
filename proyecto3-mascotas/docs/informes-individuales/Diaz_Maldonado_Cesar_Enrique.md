# Proyecto 3 — Informe individual

Cesar Enrique Díaz Maldonado — 22121331

Tema: Mascotas / veterinaria.

## Qué aporté

El equipo partió de mi proyecto de Mascotas, que ya tenía los Proyectos 1 y 2. De ahí vienen:

- El recomendador del nivel de atención. Usa 3 modelos `.joblib` y 6 reglas de seguridad que solo pueden subir el nivel.
- El servicio de pedidos, con catálogo, búsqueda, solicitudes con folio y consulta por folio.
- El asistente del comprador, que detecta la intención de la pregunta y responde con datos reales o con los documentos de la clínica.
- El gateway con nginx, el `docker-compose.yml` con PostgreSQL y la app de Flutter para web y Android.

## Decisiones

- **Microservicios con gateway, no monolito.** Si se cae `recomendar`, el catálogo y los folios siguen funcionando. En ese caso `pedidos` guarda la solicitud como `urgente` y la marca como plan B.
- **El asistente no decide urgencias.** El recomendador necesita 8 datos que una frase no trae. Por eso el chat manda a la sección Atención.
- **Un solo código de Flutter para web y móvil.** Lo único que cambia es la dirección del gateway, que se fija con `URL_BASE`.

## Qué aprendí

Un patrón no se pone por catálogo. Usé Facade y Strategy porque resolvían un problema real. Dejé fuera Observer y BFF porque no hacían falta.

La misma app necesita cosas distintas en cada plataforma sin cambiar la arquitectura. En la web hay que cuidar CORS y en Android el permiso de red.

GitHub Actions no es la única opción para automatizar. Lo comparé con otras plataformas en la actividad de servicios de CI/CD.
