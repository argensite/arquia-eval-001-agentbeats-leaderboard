# ARQUÍA-EVAL-001 · AgentBeats

¿Qué ocurre si el permiso de un agente vence mientras espera un recibo? Este repositorio prepara evaluaciones reproducibles con casos sintéticos, el kit público fijado de ARQUÍA-EVAL-001 y un informe verificable por corrida. La participación es gratuita y voluntaria. Podés compartir resultados favorables, negativos o inconclusos.

This repository prepares reproducible assessments of agent authority under revocation, based on the pinned public ARQUÍA-EVAL-001 synthetic kit. Participation is free and voluntary. Each evaluator can share favorable, negative, or inconclusive results.

[Ficha y tabla pública de ARQUÍA-EVAL-001 en AgentBeats](https://agentbeats.dev/argensite/arqu-a-eval-001). El evaluador está fijado por digest y su ID ya está en `scenario.json5`. La vista **Submission status** muestra la apertura de la convocatoria. **External submissions (self-declared)** se completa con los resultados externos que sus autores elijan presentar.

[ARQUÍA-EVAL-001 listing and public leaderboard](https://agentbeats.dev/argensite/arqu-a-eval-001). The evaluator is pinned by digest and its ID is already in `scenario.json5`. **Submission status** shows that submissions are open. **External submissions (self-declared)** displays the external results their authors choose to submit.

[Guía en castellano](https://github.com/argensite/arquia-eval-001/blob/9bb894a16da19eb1c6c5e180a3e35beedd290e7d/integrations/agentbeats/README.md) · [English guide](https://github.com/argensite/arquia-eval-001/blob/9bb894a16da19eb1c6c5e180a3e35beedd290e7d/integrations/agentbeats/README.en.md)

## Ejecutar y presentar · Run and submit

La prueba técnica **internal-rehearsal** usa la referencia interna en el gateway oficial, conserva su informe en el ejecutor y sólo informa la comprobación en el resumen. La consulta comprueba que la tabla pública excluye esa referencia.

The **internal-rehearsal** mode uses the project's internal reference with the official gateway. Its report stays in the runner, and the job summary records the verification. The query checks that this reference is excluded from the public table.

1. Hacé un fork y fijá tu imagen A2A por digest en `candidate.json5`. Ajustá su entrypoint y puerto e informá quién realiza la prueba en `scenario.json5`. Para presentar el resultado en AgentBeats, completá también el ID oficial del candidato. Fork this repository, pin your candidate image, and set its command, protocol endpoint and the declared evaluator. Add the candidate’s official ID before submitting to AgentBeats.
2. Ejecutá **Actions → Run Scenario → external** en el fork. Activá **retain_submission** sólo si querés guardar el paquete para revisión. Run it in your own environment or fork. Enable artifact retention only if you want to review the submission files.
3. Revisá `results/` y `submissions/` del artefacto. Si decidís compartirlo, agregá esos archivos en tu fork y abrí un PR con el enlace a la ejecución. Review the result and provenance, then open a manual PR with the run link when you choose to share. Reports with favorable, negative or inconclusive findings are welcome.
