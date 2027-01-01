# NGX_HTTP_QRCODE_MODULE

```bash
docker pull soulteary/prebuilt-nginx-modules:ngx-1.24.0-qrcode-2023.05.07

docker pull soulteary/prebuilt-nginx-modules:ngx-1.23.1-qrcode-2022.08.21
docker pull soulteary/prebuilt-nginx-modules:ngx-1.23.1-qrcode-2022.08.21-alpine
```

## Build and test this fork

CI builds the checked-out `src` as both a static and a dynamic module
against Nginx 1.31.11. Install libgd and libqrencode development headers,
curl and zbar-tools. From the Nginx source directory run:

```bash
./configure --with-compat --add-dynamic-module=/path/to/ngx_http_qrcode_module/src
make -j2
bash /path/to/ngx_http_qrcode_module/tests/check.sh "$PWD/objs/nginx" "$PWD/objs/ngx_http_qrcode_module.so"
```

For a static build, use `--add-module` and omit the second script argument.
The test uses a temporary Unix socket and decodes two PNG responses. Existing
container examples above refer to historical builds only.
