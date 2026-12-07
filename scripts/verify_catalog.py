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

EXPECTED_ALBUMS = 23
EXPECTED_SONGS = 362

assert len(albums) == EXPECTED_ALBUMS, (
    f"Se esperaban {EXPECTED_ALBUMS} álbumes; hay {len(albums)}"
)
assert len(songs) == EXPECTED_SONGS, (
    f"Se esperaban {EXPECTED_SONGS} canciones; hay {len(songs)}"
)
assert all(album.get("titulo") for album in albums)
assert all(song.get("titulo") for song in songs)
expected_concerts = {
    "Concierto Becerril 2001": 20,
    "Concierto La Riviera 19 oct 2012": 14,
    "Concierto Sala Kaya (Guadarrama) 2025": 19,
    "Concierto Marbella 22-Ago-2025": 23,
    "Concierto Sala El Sol 18-Mayo-2025": 24,
}
for title, expected_tracks in expected_concerts.items():
    concert = next(album for album in albums if album["titulo"] == title)
    assert concert["portada_url"] == "asset://ConcertArtwork"
    assert len(concert["canciones"]) == expected_tracks
    assert [song["numero"] for song in concert["canciones"]] == list(range(1, expected_tracks + 1))
    assert all(has_audio(song) for song in concert["canciones"])
ineditas = next(album for album in albums if album["titulo"] == "Inéditas")
assert len(ineditas["canciones"]) == 10
assert all(has_audio(song) for song in ineditas["canciones"])
expected_new_ineditas = {
    "Anis Del Mono Jingle": "Anis%20Del%20Mono%20Jingle.mp3",
    "La piña colada": "La%20pi%C3%B1a%20colada.mp3",
    "Triste": "Triste.mp3",
    "Polkas de la edad": "Polkas%20de%20la%20edad.mp3",
    "Tu como yo": "Tu%20como%20yo.mp3",
}
ineditas_by_title = {song["titulo"]: song for song in ineditas["canciones"]}
for title, filename in expected_new_ineditas.items():
    assert ineditas_by_title[title]["pingui_mp3_url"].endswith(f"/mp3nuevos/{filename}")

special_artwork = {
    "Concierto Becerril 2001": "ConcertArtwork",
    "Concierto La Riviera 19 oct 2012": "ConcertArtwork",
    "Concierto Sala Kaya (Guadarrama) 2025": "ConcertArtwork",
    "Concierto Marbella 22-Ago-2025": "ConcertArtwork",
    "Concierto Sala El Sol 18-Mayo-2025": "ConcertArtwork",
    "Maquetas": "DemosArtwork",
    "Libro de letras": "LyricsBookArtwork",
    "Inéditas": "IneditasArtwork",
}
assets = path.parents[1] / "Assets.xcassets"
for title, asset_name in special_artwork.items():
    album = next(album for album in albums if album["titulo"] == title)
    assert album["portada_url"] == f"asset://{asset_name}"
    assert (assets / f"{asset_name}.imageset" / "Contents.json").is_file()
print(f"Catálogo válido: {len(albums)} álbumes, {len(songs)} canciones, {len(playable)} con audio.")
