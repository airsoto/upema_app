#!/usr/bin/env python3
import json
from pathlib import Path

path = Path(__file__).parents[1] / "UPEMA" / "Resources" / "discografia.json"
catalog = json.loads(path.read_text(encoding="utf-8"))
albums = catalog.get("albumes", [])
songs = [song for album in albums for song in album.get("canciones", [])]
def has_audio(song):
    direct_fields = ("download_url", "pingui_mp3_url", "mp3_128_url_temporal", "track_url")
    if any((song.get(field) or "").strip() for field in direct_fields):
        return True
    return any((link.get("url") or "").strip() for link in song.get("enlaces_audio", []))


playable = [song for song in songs if has_audio(song)]

EXPECTED_ALBUMS = 18
EXPECTED_SONGS = 251

assert len(albums) == EXPECTED_ALBUMS, (
    f"Se esperaban {EXPECTED_ALBUMS} álbumes; hay {len(albums)}"
)
assert len(songs) == EXPECTED_SONGS, (
    f"Se esperaban {EXPECTED_SONGS} canciones; hay {len(songs)}"
)
assert all(album.get("titulo") for album in albums)
assert all(song.get("titulo") for song in songs)
assert [album["titulo"] for album in albums[-3:]] == ["Concierto", "Maquetas", "Libro de letras"]
assert next(album for album in albums if album["titulo"] == "Concierto")["canciones"] == []
print(f"Catálogo válido: {len(albums)} álbumes, {len(songs)} canciones, {len(playable)} con audio.")
