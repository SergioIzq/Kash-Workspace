## 1. Backend (back)

- [ ] 1.1 Comprobar que `tokens-api-con-permisos` está fusionado en `develop` antes de crear la rama
- [ ] 1.2 Crear el record y la configuración EF de `banca_verificados` y generar la migración, que solo debe crear esa tabla (design, decisión 1)
- [ ] 1.3 Implementar verificar y deshacer la verificación, y excluir los verificados en `GetSinConfirmarAsync`
- [ ] 1.4 Implementar la búsqueda de candidatos con su duplicado, con un filtro que también use el enlace (design, decisión 3)
- [ ] 1.5 Implementar el enlace sin duplicado (design, decisión 4)
- [ ] 1.6 Extraer de `DeshacerAutomaticoAsync` la compensación de saldo, sin cambiar su comportamiento: sus pruebas actuales siguen pasando
- [ ] 1.7 Implementar el enlace con duplicado para los dos valores de `conservar`, incluidas las ocurrencias de programados (design, decisión 5)
- [ ] 1.8 Añadir los cuatro endpoints a `BancaController`
- [ ] 1.9 Cubrir en `BancaTests` los escenarios de la spec: candidatos de cada estado, enlace, duplicado en los dos sentidos con su saldo, 409 sin elegir, datos de otro usuario y verificación
- [ ] 1.10 Ejecutar `dotnet build Kash/Kash.sln -v q -nologo` y todas las pruebas de `Kash.Tests`

## 2. Frontend (front)

- [ ] 2.1 Añadir a `banca.service.ts` los modelos y las cuatro llamadas
- [ ] 2.2 Añadir a cada fila del aviso «Buscar en el banco» y «Ya está verificado», esta última con «Deshacer» en el mensaje posterior
- [ ] 2.3 Crear el diálogo de búsqueda: candidatos, importes distintos destacados y estado sin resultados
- [ ] 2.4 Añadir al diálogo la elección de cuál conservar cuando hay duplicado
- [ ] 2.5 Recargar la bandeja tras cada acción y comprobar que se actualizan el aviso, el contador del dashboard y los iconos de confirmado
- [ ] 2.6 Ejecutar `npm run build`
- [ ] 2.7 Comprobar en el navegador, en escritorio y móvil, los escenarios `[FRONT]` de la spec
