---
description: Limpiar worktrees y sus ramas sin perder trabajo pendiente
---

Cargá la skill `worktree-cleanup` y seguí su procedimiento para limpiar los worktrees del repositorio indicado o del repositorio actual.
Eliminá automáticamente solo los candidatos que superen todas sus verificaciones de seguridad. Conservá y reportá los casos dudosos.
La skill es la fuente de verdad del procedimiento.
Al finalizar, mostrá la tabla de todos los worktrees no eliminados con sus commits sin pushear, archivos sin commitear y motivo de conservación, según las reglas de reporte de la skill.

Repositorio o contexto adicional del usuario: $ARGUMENTS
