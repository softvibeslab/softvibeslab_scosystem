# Historia Enriquecida: Redondeo correcto del total con descuento

**Readiness:** LISTA
**ID:** `BUG-0000` (ficticio)
**Solicitante:** Soporte al cliente
**Product Owner (aprueba):** Product Owner de precios
**Enriquecido por:** agente + backend-dev
**Fecha:** 2026-10-12
**Version:** v2

> Ejemplo ficticio y neutral de una historia enriquecida y aprobada antes del FTD
> `ftd.md` de esta carpeta. El solicitante no entrego datos ni escenarios: el agente los
> propuso y simulo, y el PO los acepto. Verificar con:
> `install/verify-story.sh examples/ftd-fix-discount-rounding/historia.md`.

## 1. Resumen Ejecutivo

- **Que se va a hacer:** que el total con descuento porcentual se redondee al centavo mas cercano (half-up), igual que en la regla de precios.
- **Por que ahora:** soporte recibe reclamos porque el recibo muestra un centavo menos que el calculo que el cliente hace a mano.
- **Costo de no hacerlo:** reclamos recurrentes y diferencias de conciliacion de un centavo por transaccion.
- **Alternativa mas barata considerada:** explicar la diferencia en el recibo; no basta porque contradice la regla de precios vigente.

## 2. Historia

Como cliente, quiero que el total con descuento coincida con el calculo redondeado al centavo, para confiar en el monto que pago.

- **Problema actual:** 10.249 se muestra como 10.24 (truncado).
- **Metrica de exito:** cero reclamos de diferencia de centavo en el mes siguiente al despliegue.

## 3. Insumos Recibidos

| Insumo | Existe | Ubicacion / referencia | Accion |
|---|---|---|---|
| Descripcion del requerimiento | Si | ticket BUG-0000 | usar |
| Diseno (mockup, prototipo, wireframe) | No aplica | sin cambio de interfaz | ninguna |
| Criterios de aceptacion | No | - | proponer (Propuesto IA) |
| Escenarios de prueba | No | - | proponer (Propuesto IA) |
| Datos de prueba | No | - | simular (Simulado IA) |
| Reglas de negocio | Si | regla de precios: redondeo half-up al centavo | usar |
| Contratos o integraciones | No aplica | sin cambio de contrato | ninguna |

### Fuentes De Contexto

**Modo de contexto:** workspace

| Fuente | Tipo | Consultada | Referencia | Aporte |
|---|---|---|---|---|
| servicio de precios | repo workspace | Si | rama main, funcion de descuento | confirma el truncamiento a dos decimales |
| regla de precios | documento | Si | documento de reglas vigente | define el redondeo half-up |

## 4. Hechos Y Supuestos

| Tipo | Enunciado | Fuente / base | Riesgo si es falso |
|---|---|---|---|
| Hecho | La regla de precios exige redondeo half-up al centavo. | documento de regla de precios | - |
| Hecho | El servicio de precios trunca a dos decimales. | reproduccion del bug | - |
| Supuesto | Los montos negativos (devoluciones) usan la misma regla. | practica contable comun | Q-02, confirmado por el PO |

## 5. Alcance

**Incluye:**

- Calculo del total con descuento porcentual en el servicio de precios.

**No incluye:**

- Cambiar la regla de precios o el formato del recibo.
- Recalcular transacciones historicas.

## 6. Usuarios, Roles Y Permisos

| Rol | Que puede hacer | Que no puede hacer |
|---|---|---|
| Cliente | ver el total con descuento | modificar el calculo |

## 7. Flujos

**Flujo principal:**

1. El cliente aplica un descuento porcentual a su compra.
2. El servicio calcula el total y lo redondea half-up al centavo.
3. El recibo muestra el total redondeado.

**Flujos alternos y de error:**

- FA-01: descuento de 0 % -> el total no cambia.
- FA-02: descuento invalido (mayor a 100 %) -> se rechaza con el error existente.

## 8. Reglas De Negocio

| ID | Regla | Fuente | Ejemplo |
|---|---|---|---|
| BR-01 | El total se redondea half-up al centavo. | regla de precios | 10.245 -> 10.25 |
| BR-02 | Montos negativos siguen la misma regla. | decision del PO (Q-02) | -10.245 -> -10.25 |

## 9. Diseno

**Estado del diseno:** No aplica
**Fuente del diseno:** sin cambio de interfaz; el recibo conserva su formato.

| Pantalla / componente | Existe en el diseno | Estados cubiertos (carga, vacio, error, exito) | Observaciones |
|---|---|---|---|
| Recibo | Si | exito | solo cambia el valor mostrado |

## 10. Datos, Contratos E Integraciones

| Elemento | Tipo | Cambio esperado | Responsable |
|---|---|---|---|
| Servicio de precios | cambio | funcion de redondeo del descuento | backend |

## 11. Criterios De Aceptacion

| ID | Origen | Criterio (Dado / Cuando / Entonces) | Tipo | Estado PO | Comentario PO |
|---|---|---|---|---|---|
| AC-01 | Propuesto IA | Dado un subtotal de 11.388 y 10 % de descuento, cuando se calcula el total, entonces el total es 10.25 | positivo | Aceptado | correcto |
| AC-02 | Propuesto IA | Dado un total exacto a dos decimales, cuando se calcula, entonces el total no cambia | borde | Aceptado | - |
| AC-03 | Propuesto IA | Dado un total con tercer decimal 5, cuando se calcula, entonces redondea hacia arriba | borde | Aceptado | - |
| AC-04 | Propuesto IA | Dado una devolucion con total -10.245, cuando se calcula, entonces el total es -10.25 | negativo | Aceptado | segun Q-02 |
| AC-05 | Propuesto IA | Dado un descuento de 150 %, cuando se calcula, entonces se rechaza con el error existente | negativo | Descartado | ya cubierto por la validacion actual |

## 12. Escenarios De Prueba (Funcionales Y De Usuario)

| ID | AC cubiertos | Tipo | Precondicion | Pasos | Resultado esperado | Datos | Nivel de prueba | Origen | Estado PO |
|---|---|---|---|---|---|---|---|---|---|
| ESC-01 | AC-01, AC-03 | positivo | catalogo de prueba cargado | 1. aplicar descuento 2. calcular total | total redondeado half-up | DS-01 | unit | Propuesto IA | Aceptado |
| ESC-02 | AC-02 | borde | catalogo de prueba cargado | 1. aplicar descuento a total exacto 2. calcular | total sin cambio | DS-01 | unit | Propuesto IA | Aceptado |
| ESC-03 | AC-04 | negativo | devolucion registrada | 1. calcular total de la devolucion | total negativo redondeado half-up | DS-02 | unit | Propuesto IA | Aceptado |
| ESC-04 | AC-01 | positivo | ambiente de UAT | 1. comprar con cupon de 10 % 2. revisar recibo | recibo muestra 10.25 | DS-01 | UAT manual | Propuesto IA | Aceptado |

## 13. Datos De Prueba

| ID | Descripcion | Origen | Registros | Por que aplica (regla / AC) | Validado PO | Comentario PO |
|---|---|---|---|---|---|---|
| DS-01 | Compras con descuento porcentual | Simulado IA | 3 | BR-01; AC-01, AC-02, AC-03 | Si | valores representativos |
| DS-02 | Devoluciones con descuento | Simulado IA | 1 | BR-02; AC-04 | Si | - |

### DS-01 - Compras con descuento porcentual

| Subtotal | Descuento | Total esperado | Nota |
|---|---|---|---|
| 11.388 | 10 % | 10.25 | caso del reclamo (10.2492) |
| 20.00 | 25 % | 15.00 | total exacto, no cambia |
| 10.05 | 50 % | 5.03 | tercer decimal 5 (5.025) |

### DS-02 - Devoluciones con descuento

| Subtotal | Descuento | Total esperado | Nota |
|---|---|---|---|
| -20.49 | 50 % | -10.25 | devolucion: -10.245 redondea half-up a -10.25 (BR-02) |

## 14. Mapa De Cobertura

| AC | Escenarios | Datos | Estado |
|---|---|---|---|
| AC-01 | ESC-01, ESC-04 | DS-01 | cubierto |
| AC-02 | ESC-02 | DS-01 | cubierto |
| AC-03 | ESC-01 | DS-01 | cubierto |
| AC-04 | ESC-03 | DS-02 | cubierto |

## 15. Requisitos No Funcionales

| ID | Atributo | Requisito medible |
|---|---|---|
| NFR-01 | Rendimiento | No aplica: el cambio no agrega trabajo medible al calculo. |

## 16. Seguridad, Privacidad Y Casos Borde

- **Datos sensibles involucrados:** ninguno; montos ficticios.
- **Permisos y abuso:** sin cambio de permisos.
- **Casos borde:** total exacto, tercer decimal 5, montos negativos.
- **Mensajes de error al usuario:** sin cambios.

## 17. Puntos Abiertos

| ID | Tipo | Categoria | Pregunta o supuesto | Recomendacion IA | Impacto si se decide mal | Bloquea | Para quien | Respuesta / decision | Estado |
|---|---|---|---|---|---|---|---|---|---|
| Q-01 | Pregunta | Datos y estado | Se recalculan transacciones historicas? | No; solo hacia adelante | conciliacion inconsistente | Si | PO | No se recalculan | Respondida |
| Q-02 | Supuesto | Reglas de negocio | Las devoluciones usan la misma regla | Si, half-up simetrico | diferencias en devoluciones | Si | PO | Confirmado | Validado |
| Q-03 | Diferida | Operacion | Avisar a soporte del cambio? | Nota interna al desplegar | ninguno para el codigo | No | Soporte | Se decide al desplegar | Diferida |

## 18. Dependencias Y Riesgos

| Tipo | Descripcion | Mitigacion | Responsable |
|---|---|---|---|
| riesgo | otros consumidores dependen del truncamiento | buscar usos de la funcion antes del cambio | backend |

## 19. Estrategia De Pruebas TDD

| Escenario | Prueba automatizada prevista | Nivel | Datos (fixture) |
|---|---|---|---|
| ESC-01 | Discount_RoundsHalfUp | unit | DS-01 |
| ESC-02 | Discount_ExactTotalUnchanged | unit | DS-01 |
| ESC-03 | Discount_RefundRoundsHalfUp | unit | DS-02 |

## 20. Documentacion A Producir

- [x] Notas de version: "El total con descuento se redondea al centavo mas cercano."

## 21. Carril Recomendado

- **Carril:** FTD
- **Razon:** una sola capa, sin contrato, esquema ni dependencias; menos de 2 dias.
- **Estimacion gruesa:** S (medio dia)
- **Siguiente paso:** scaffold-feature --ftd fix-discount-rounding

## 22. Aprobacion Del Product Owner

**Decision del PO:** Aprobada
**Aprobado por (nombre y rol):** PO de precios (ficticio)
**Fecha de aprobacion:** 2026-10-12
**Evidencia de aprobacion (cita y canal):** "Aprobado: criterios, escenarios y datos aplican; seguir con el FTD" - comentario en el ticket BUG-0000
**Version aprobada:** v2

## 23. Revisiones

| Version | Fecha | Cambio | Motivo |
|---|---|---|---|
| v1 | 2026-10-12 | Creacion con AC, escenarios y datos propuestos por IA | ticket sin criterios ni datos |
| v2 | 2026-10-12 | AC-05 descartado; Q-02 validado | revision con el PO |
