#!/usr/bin/env python3
"""Añade al catálogo los conciertos de Becerril 2001 y Guadarrama 2025."""

from __future__ import annotations

import json
import re
import unicodedata
from pathlib import Path
from urllib.parse import quote


ROOT = Path(__file__).resolve().parents[1]
CATALOG_PATH = ROOT / "UPEMA" / "Resources" / "discografia.json"
MP3_ROOT = ROOT / "UPEMA" / "Resources" / "mp3nuevos"
RAW_BASE = "https://raw.githubusercontent.com/airsoto/upema_app/main/UPEMA/Resources/mp3nuevos"
ARTWORK = "asset://ConcertArtwork"


BECERRIL_TRACKS = [
    ("Arqueología en mi jardín", "01:20", "04:26"),
    ("Tú me indices al mal", "04:32", "08:05"),
    ("C.A.M.P.", "08:05", "10:48"),
    ("Salchichon", "10:47", "13:35"),
    ("Piernas ortopédicas", "13:40", "16:21"),
    ("Juegas con mi corazón", "16:28", "20:29"),
    ("Arzobispo Makarios", "20:41", "24:00"),
    ("Mi Café", "25:11", "28:28"),
    ("Tengo alopecia", "29:53", "32:13"),
    ("El balneario", "32:16", "36:25"),
    ("Pruebas de paternidad", "36:34", "39:19"),
    ("Atrapados en el ascensor", "39:22", "42:55"),
    ("Tu amigo fiel", "43:08", "45:25"),
    ("Hey vicky", "45:38", "48:06"),
    ("El sangriento final de Bobby Johnson", "48:07", "50:31"),
    ("Qué hay en mi pis?", "50:53", "53:22"),
    ("Espiando a mi vecina", "53:31", "57:48"),
    ("Me han sodomizao", "57:49", "1:01:00"),
    ("He-Man y Barbie", "1:01:14", "1:04:18"),
    ("Jota Jota", "1:04:39", "1:10:25"),
]

GUADARRAMA_TRACKS = [
    ("Arqueología en mi jardín", "00:21", "04:17"),
    ("Juegas con mi corazón", "04:18", "07:55"),
    ("El sendero luminoso", "08:11", "10:58"),
    ("Foie gras", "12:21", "15:31"),
    ("C.A.M.P.", "16:18", "19:04"),
    ("Jota Jota", "19:30", "23:11"),
    ("No es el mejor momento para hacerse perro-flauta", "24:24", "28:47"),
    ("Qué hay en mi pis", "30:32", "33:06"),
    ("Tú me indices al mal", "34:02", "37:37"),
    ("La balada de Benito Carrizosa", "37:52", "42:08"),
    ("Supergilipollas", "43:08", "45:49"),
    ("Un disco del Fary", "46:46", "50:30"),
    ("Mi café", "52:30", "1:00:18"),
    ("Pitis", "1:01:33", "1:04:10"),
    ("41 películas porno", "1:05:54", "1:10:33"),
    ("Atrapados en el ascensor", "1:10:56", "1:15:19"),
    ("El sangriento final de Bobby Johnson", "1:15:23", "1:18:04"),
    ("Vuelo en RyanAir", "1:18:54", "1:23:03"),
    ("Espiando a mi vecina", "1:24:51", "1:29:55"),
]

LYRICS_ALIASES = {
    "Tú me indices al mal": "Tú me induces al mal",
    "Salchichon": "El salchichón (Les cornichons)",
    "Arzobispo Makarios": "El arzobispo Makarios",
    "El sendero luminoso": "El sendero luminoso (Me persigue sin reposo)",
    "Foie gras": "Foie gras, foie gras",
    "No es el mejor momento para hacerse perro-flauta": "No es el mejor momento para hacerse perroflauta",
    "Supergilipollas": "Súper Gilipollas",
    "Vuelo en RyanAir": "Vuelo en Ryanair",
}


def seconds(value: str) -> int:
    parts = [int(part) for part in value.split(":")]
    if len(parts) == 2:
        minutes, secs = parts
        return minutes * 60 + secs
    hours, minutes, secs = parts
    return hours * 3600 + minutes * 60 + secs


def normalized(value: str) -> str:
    decomposed = unicodedata.normalize("NFKD", value).casefold()
    return "".join(character for character in decomposed if character.isalnum())


def slugify(value: str) -> str:
    ascii_value = unicodedata.normalize("NFKD", value).encode("ascii", "ignore").decode()
    return re.sub(r"[^a-z0-9]+", "_", ascii_value.lower()).strip("_")


def collect_lyrics(albums: list[dict]) -> dict[str, str]:
    result: dict[str, str] = {}
    for album in albums:
        for song in album.get("canciones", []):
            lyrics = (song.get("letra") or "").strip()
            if lyrics:
                result.setdefault(normalized(song["titulo"]), lyrics)
    return result


def build_album(
    *, title: str, year: int, folder: str, filename_suffix: str,
    reference: str, tracks: list[tuple[str, str, str]], lyrics: dict[str, str]
) -> dict:
    folder_path = MP3_ROOT / folder
    songs = []
    for number, (track_title, start, end) in enumerate(tracks, 1):
        filename = f"{track_title.removesuffix('.')}_{filename_suffix}.mp3"
        file_path = folder_path / filename
        if not file_path.is_file():
            raise FileNotFoundError(f"No se encontró el MP3: {file_path}")

        relative_url = f"{quote(folder, safe='')}/{quote(filename, safe='')}"
        audio_url = f"{RAW_BASE}/{relative_url}"
        lyrics_title = LYRICS_ALIASES.get(track_title, track_title)
        song = {
            "numero": number,
            "titulo": track_title,
            "slug": f"{slugify(track_title)}_{filename_suffix}",
            "duracion_segundos": seconds(end) - seconds(start),
            "pingui_mp3_url": audio_url,
            "enlaces_audio": [
                {
                    "tipo": "mp3",
                    "fuente": "GitHub upema_app",
                    "url": audio_url,
                    "estable": True,
                    "seccion": "Conciertos",
                    "referencia": reference,
                    "descripcion": f"Grabación en directo · {start}–{end}",
                    "imagen": ARTWORK,
                    "imagen_alt": f"{track_title} ({title})",
                }
            ],
            "fuentes_enlaces": ["github_mp3nuevos"],
            "letra": lyrics.get(normalized(lyrics_title), ""),
        }
        songs.append(song)

    return {
        "titulo": title,
        "anio": year,
        "sello": "Directo",
        "tipo": "concierto",
        "portada_url": ARTWORK,
        "canciones": songs,
        "total_canciones": len(songs),
    }


def has_audio(song: dict) -> bool:
    fields = ("download_url", "pingui_mp3_url", "mp3_128_url_temporal", "track_url")
    if any((song.get(field) or "").strip() for field in fields):
        return True
    return any((link.get("url") or "").strip() for link in song.get("enlaces_audio", []))


def main() -> None:
    catalog = json.loads(CATALOG_PATH.read_text(encoding="utf-8"))
    albums = catalog["albumes"]
    lyrics = collect_lyrics(albums)
    replaced_titles = {
        "Concierto",
        "Concierto Becerril 2001",
        "Concierto Sala Kaya (Guadarrama) 2025",
    }
    insertion_index = next(
        (index for index, album in enumerate(albums) if album["titulo"] in replaced_titles),
        len(albums),
    )
    albums = [album for album in albums if album["titulo"] not in replaced_titles]

    concert_albums = [
        build_album(
            title="Concierto Becerril 2001",
            year=2001,
            folder="concierto_becerril_2001",
            filename_suffix="concierto_becerril_2001",
            reference="Concierto Becerril-2001",
            tracks=BECERRIL_TRACKS,
            lyrics=lyrics,
        ),
        build_album(
            title="Concierto Sala Kaya (Guadarrama) 2025",
            year=2025,
            folder="concierto_guadarrama_2025",
            filename_suffix="concierto_guadarrama_2025",
            reference="Sala Kaya (Guadarrama) 05-04-2025",
            tracks=GUADARRAMA_TRACKS,
            lyrics=lyrics,
        ),
    ]
    albums[insertion_index:insertion_index] = concert_albums
    catalog["albumes"] = albums
    catalog["total_albumes_principales"] = len(albums)

    updated_with = catalog.setdefault("actualizado_con", [])
    update_note = "Conciertos Becerril 2001 y Sala Kaya Guadarrama 2025 (MP3 GitHub)"
    if update_note not in updated_with:
        updated_with.append(update_note)

    songs = [song for album in albums for song in album.get("canciones", [])]
    summary = catalog.setdefault("resumen_enlaces", {})
    summary["canciones_en_albumes_con_algun_enlace_audio"] = sum(map(has_audio, songs))
    summary["total_enlaces_audio_integrados_en_albumes"] = sum(
        bool((link.get("url") or "").strip())
        for song in songs
        for link in song.get("enlaces_audio", [])
    )
    summary["nuevos_albumes_github_anadidos"] = 4
    summary["nuevas_canciones_github_anadidas"] = 110
    summary["nuevas_canciones_github_por_album"] = {
        "Concierto Becerril 2001": 20,
        "Concierto Sala Kaya (Guadarrama) 2025": 19,
        "Maquetas": 51,
        "Libro de letras": 20,
    }

    CATALOG_PATH.write_text(
        json.dumps(catalog, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    print(
        f"Catálogo actualizado: {len(albums)} álbumes, {len(songs)} canciones; "
        "añadidos 2 conciertos y 39 audios."
    )


if __name__ == "__main__":
    main()
