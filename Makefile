.PHONY: site serve deploy

# Build the site and then remove all subdirectories (i.e., all normal pages).
# We currently *only* produce an index.html with all the content; the actual
# pages are unnecessary.
#
# ZOLA_CONFIG, if set, is passed to zola as --config — the main site's own
# Makefile builds this with ZOLA_CONFIG=config.nested.toml to get its navbar
# nested in; standalone builds (this file's default target, `make site` with
# no arguments) leave it unset and use plain config.toml, with no navbar.
site:
	rm -rf public
	zola $(if $(ZOLA_CONFIG),--config $(ZOLA_CONFIG)) build
	rm -r $(shell echo public/*/)
	rm public/sitemap.xml

serve:
	zola serve -O

# Deployment.
RSYNCARGS := --compress --recursive --checksum --itemize-changes \
	--delete -e ssh --perms --chmod=Du=rwx,Dgo=rx,Fu=rw,Fog=r
DEST := cam:public_html/styleguide
deploy: site
	rsync $(RSYNCARGS) ./public/ $(DEST)
