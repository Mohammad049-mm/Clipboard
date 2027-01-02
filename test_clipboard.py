import importlib.machinery
import importlib.util
import time
from unittest.mock import patch
import pytest

# Datei "clipboard" ohne .py-Endung als Modul laden
loader = importlib.machinery.SourceFileLoader("clipboard_mod", "./clipboard")
spec = importlib.util.spec_from_loader(loader.name, loader)
clipboard_mod = importlib.util.module_from_spec(spec)
loader.exec_module(clipboard_mod)


@pytest.fixture
def app(tmp_path, monkeypatch):
    # Test-Verzeichnisse umleiten, damit deine echte Historie unberührt bleibt
    img_dir = tmp_path / "images"
    thumb_dir = tmp_path / "thumbs"
    img_dir.mkdir()
    thumb_dir.mkdir()

    monkeypatch.setattr(clipboard_mod, "DATA_DIR", str(tmp_path))
    monkeypatch.setattr(clipboard_mod, "IMG_DIR", str(img_dir))
    monkeypatch.setattr(clipboard_mod, "THUMB_DIR", str(thumb_dir))
    monkeypatch.setattr(clipboard_mod, "HISTORY_FILE", str(tmp_path / "history.json"))

    return clipboard_mod.ClipboardApp()


def test_analyze_text_and_link(app):
    now = time.time()
    kind, title, _, _, _ = app.analyze_item({"text": "Hallo Welt", "timestamp": now})
    assert kind == "text"
    assert title == "Hallo Welt"

    kind_link, title_link, _, _, _ = app.analyze_item(
        {"text": "https://github.com", "timestamp": now}
    )
    assert kind_link == "link"
    assert title_link == "https://github.com"


def test_add_and_deduplicate_text(app):
    with patch.object(app, "refresh_list"):
        app._add_text_to_history("Erster Eintrag")
        app._add_text_to_history("Zweiter Eintrag")
        # Erneutes Kopieren von "Erster Eintrag" nach Reset von last_text
        app.last_text = ""
        app._add_text_to_history("Erster Eintrag")

    assert len(app.history) == 2
    assert app.history[0]["text"] == "Erster Eintrag"


def test_pin_protects_from_clear_unpinned(app):
    with patch.object(app, "refresh_list"):
        app._add_text_to_history("Ungepinnt")
        app._add_text_to_history("Wichtig")
        app.history[0]["pinned"] = True
        app.clear_unpinned()

    assert len(app.history) == 1
    assert app.history[0]["text"] == "Wichtig"

