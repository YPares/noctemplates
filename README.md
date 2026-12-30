# Noctalia templates

Personal Noctalia app templates, complementing the [community catalog](https://github.com/noctalia-dev/community-templates)
by adding support for several other apps.

## Layout

One directory per app, named after the template id:

```
caelmark/
  template.toml   # manifest: catalog entry and render targets
  noctalia.css    # input file, in Noctalia's template syntax
  README.md       # setup notes
```

## Using a template

Point a user template at the working copy in `~/.config/noctalia/config.toml`:

```toml
[theme.templates.user.caelmark]
input_path  = "~/dev/noctemplates/caelmark/noctalia.css"
output_path = "$XDG_CONFIG_HOME/cael/caelmark/themes/noctalia.css"
```

Check it with `noctalia theme --list-templates`.
