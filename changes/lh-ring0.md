+++
kind = "fixed"
+++
When a package's warning used a name declared in `meta.warnings` and also had a field in the wrong form, such as `option = "config.x"`, Kix stopped with an error that wrongly said the declared name was not a known finding name and left it out. The error now keeps the name and reports only the field that is wrong.
