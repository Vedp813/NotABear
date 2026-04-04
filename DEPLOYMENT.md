Railway deployment notes
========================

Use one of these Start Command options in Railway (Service → Settings → Start Command):

- Recommended (use wrapper script in repo):

  bash scripts/start-serve.sh

- Direct npx command (no repo changes required):

  npx --yes serve docs -c $PWD/serve.json -p $PORT

Why these work
- The `serve` CLI expects a port number for `-p` or a `tcp://host:port` URI for `-l`.
- The previous `-l 0.0.0.0:$PORT` form can produce an invalid URI when `$PORT` is empty (or if `serve` expects a scheme), causing the process to crash and Railway to return 502 errors.
- The previous `-s` mode redirected `.html` URLs (for example Google Search Console verification files), which caused ownership verification to fail.

Notes
- The wrapper defaults to port `8080` when `PORT` is not set: it will use `$PORT` when Railway provides it.
- If Railway uses a Dockerfile, set the container start command to `bash scripts/start-serve.sh` or update the CMD accordingly.
