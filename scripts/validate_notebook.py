#!/usr/bin/env python3
"""Static validation for the MaquinaV7 source notebook; does not launch a desktop."""
from __future__ import annotations
import ast
import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parents[1]
NOTEBOOK = ROOT / "notebooks" / "MaquinaV7-Kaggle-original.ipynb"


def main() -> int:
    if not NOTEBOOK.is_file():
        print(f"ERRO: notebook não encontrado: {NOTEBOOK}")
        return 1
    try:
        nb = json.loads(NOTEBOOK.read_text(encoding="utf-8"))
    except Exception as exc:
        print(f"ERRO: JSON inválido: {exc}")
        return 1

    cells = nb.get("cells")
    if not isinstance(cells, list) or not cells:
        print("ERRO: notebook sem lista de células.")
        return 1

    code_count = 0
    errors: list[str] = []
    for index, cell in enumerate(cells):
        if cell.get("cell_type") != "code":
            continue
        code_count += 1
        source = cell.get("source", "")
        if isinstance(source, list):
            source = "".join(source)
        if cell.get("outputs"):
            errors.append(f"célula {index}: contém outputs; limpe resultados antes de publicar")
        try:
            ast.parse(source, filename=f"cell-{index}")
        except SyntaxError as exc:
            errors.append(f"célula {index}: sintaxe Python inválida na linha {exc.lineno}: {exc.msg}")

    if code_count == 0:
        errors.append("nenhuma célula de código encontrada")
    if errors:
        for item in errors:
            print("ERRO:", item)
        return 1

    print(f"OK: notebook JSON válido; {len(cells)} células ({code_count} de código).")
    print("OK: células Python passaram na análise estática.")
    print("NOTA: validação não instala XFCE/Selkies nem inicia sessão remota.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
