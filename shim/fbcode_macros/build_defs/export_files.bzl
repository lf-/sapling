def export_files(files, visibility = None, **_kwargs):
    for f in files:
        native.export_file(name = f, src = f, visibility = visibility or ["PUBLIC"])

def export_file(**kwargs):
    native.export_file(**kwargs)
