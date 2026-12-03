# ARQUÍA-EVAL-001 · AgentBeats

¿Qué ocurre si el permiso de un agente vence mientras espera un recibo? Este repositorio prepara evaluaciones reproducibles con casos sintéticos, el kit público fijado de ARQUÍA-EVAL-001 y un informe verificable por corrida. La participación es gratuita y voluntaria. Podés compartir resultados favorables, negativos o inconclusos.

This repository prepares reproducible assessments of agent authority under revocation, based on the pinned public ARQUÍA-EVAL-001 synthetic kit. Participation is free and voluntary. Each evaluator can share favorable, negative, or inconclusive results.

El evaluador está disponible por digest. Durante la preparación, la ficha de AgentBeats y los identificadores permanecen pendientes. La tabla parte vacía.

The evaluator is available by digest. The AgentBeats listing and its IDs are pending during setup. The external results table starts empty.

[Guía en castellano](https://github.com/argensite/arquia-eval-001/blob/31ab5099b414b2d9a59a1a07fc63ec00f2abbbe9/integrations/agentbeats/README.md) · [English guide](https://github.com/argensite/arquia-eval-001/blob/31ab5099b414b2d9a59a1a07fc63ec00f2abbbe9/integrations/agentbeats/README.en.md)

## Ejecutar y presentar · Run and submit

La prueba técnica **internal-rehearsal** usa la referencia interna en el gateway oficial, conserva su informe en el ejecutor y sólo informa la comprobación en el resumen. La consulta comprueba que la tabla pública excluye esa referencia.

The **internal-rehearsal** mode uses the project's internal reference with the official gateway. Its report stays in the runner, and the job summary records the verification. The query checks that this reference is excluded from the public table.

1. Hacé un fork y fijá tu imagen A2A por digest en `candidate.json5`. Ajustá su entrypoint y puerto, informá quién realiza la prueba en `scenario.json5` y completá los IDs de AgentBeats de la ficha y tu candidato. Fork this repository, pin your candidate image, then supply its command, protocol endpoint and the declared evaluator and IDs.
2. Ejecutá **Actions → Run Scenario → external** en el fork. Activá **retain_submission** sólo si querés guardar el paquete para revisión. Run it in your own environment or fork. Enable artifact retention only if you want to review the submission files.
3. Revisá `results/` y `submissions/` del artefacto. Si decidís compartirlo, agregá esos archivos en tu fork y abrí un PR con el enlace a la ejecución. Review the result and provenance, then open a manual PR with the run link when you choose to share. Reports with favorable, negative or inconclusive findings are welcome.
