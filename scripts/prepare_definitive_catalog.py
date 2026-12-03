#!/usr/bin/env python3
"""Prepara el catálogo definitivo retirando las entradas indicadas de Concierto."""

from __future__ import annotations

import argparse
import json
import unicodedata
from pathlib import Path


REMOVED_CONCERT_TITLES = {
    "1989. Arqueología En Mi Jardín. TV Gallega",
    "Juegas Con Mi Corazón (Un Pingüino En Mi Ascensor). En Directo En Joy Eslava, 2 2 2007",
    "La Balada De Benito Carrizosa (Un Pingüino En Mi Ascensor), TV Gallega 1990",
    "Los Papeles De Regalo Navideños De Un Pingüino En Mi Ascensor",
    "Un Pingüino En Mi Ascensor Pide Excusas Por La Campaña De Promoción Del Concierto En La Sala El Sol",
    "Un Pingüino En Mi Ascensor Promo Concierto El Sol 23 6 2022",
    "Como Se Grabó El Primer Disco De Un Pingüino En Mi Ascensor",
}


def normalized(value: str) -> str:
    return unicodedata.normalize("NFC", value).casefold()


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path)
    parser.add_argument("destination", type=Path)
    args = parser.parse_args()

    catalog = json.loads(args.source.read_text(encoding="utf-8"))
    concert = next(album for album in catalog["albumes"] if album["titulo"] == "Concierto")
    targets = {normalized(title) for title in REMOVED_CONCERT_TITLES}
    found = {normalized(song["titulo"]) for song in concert["canciones"] if normalized(song["titulo"]) in targets}
    missing = targets - found
    if missing:
        raise RuntimeError(f"No se encontraron {len(missing)} canciones solicitadas en Concierto")

    concert["canciones"] = [song for song in concert["canciones"] if normalized(song["titulo"]) not in targets]
    if "total_canciones" in concert:
        concert["total_canciones"] = len(concert["canciones"])

    args.destination.write_text(json.dumps(catalog, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    total = sum(len(album.get("canciones", [])) for album in catalog["albumes"])
    print(f"Catálogo definitivo: {len(catalog['albumes'])} álbumes, {total} canciones; Concierto tiene {len(concert['canciones'])} entradas")


if __name__ == "__main__":
    main()
