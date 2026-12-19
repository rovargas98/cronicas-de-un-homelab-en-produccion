# Jellyfin Documentation (Unified)


<!-- source: general/administration/configuration.md -->

# Configuration

There are several entry points available for administrators to manage the configuration of their server. This section aims to outline all those configuration methods, explain what options are available, and what each option does.

:::note

The configuration options here are distinct from the [runtime settings](/docs/general/server/settings) available from the Administrator Dashboard in the web client. The configuration options here are generally meant to be static and set before starting the server.

:::

## Command Line Options

Documentation for the available command line options can be obtained by adding the `--help` flag when running the Jellyfin executable.

## Server Paths

The file paths used by the server are determined according to the rules outlined below. In general, the [XDG specification](https://specifications.freedesktop.org/basedir-spec/latest/) is followed by default for non-Windows systems.

### Data Directory

This is the directory that will hold all Jellyfin data and is also used as a default base directory for some other paths below. It is set from the following sources in order of decreasing precedence.

1. Command line option `--datadir`, if specified
2. Environment variable `JELLYFIN_DATA_DIR`, if specified
3. `<%ProgramData%>\Jellyfin\Server`, if launching from the Windows Tray app.
4. `<%LocalAppData%>\jellyfin`, if launching the Windows server directly.
5. `$XDG_DATA_HOME/jellyfin`, if `$XDG_DATA_HOME` exists
6. `$HOME/.local/share/jellyfin`

:::note

Windows users can also specify the data directory using a Windows Registry string key called `DataFolder` located at `Computer\HKEY_LOCAL_MACHINE\SOFTWARE\WOW6432Node\Jellyfin\Server`

An additional string key called `InstallFolder` in `Computer\HKEY_LOCAL_MACHINE\SOFTWARE\WOW6432Node\Jellyfin\Server` can also specify the install location.

:::

### Configuration Directory

This is the directory containing the server configuration files. It is set from the following sources in order of decreasing precedence.

1. Command line option `--configdir`, if specified
2. Environment variable `JELLYFIN_CONFIG_DIR`, if specified
3. `<Data Directory>/config`, if it exists or if running on Windows
4. `$XDG_CONFIG_HOME/jellyfin` if `$XDG_CONFIG_HOME` exists
5. `$HOME/.config/jellyfin`

### Cache Directory

This is the directory containing the server cache. It is set from the following sources in order of decreasing precedence.

1. Command line option `--cachedir`, if specified
2. Environment variable `$JELLYFIN_CACHE_DIR`, if specified
3. `<Data Directory>/cache`, if Windows
4. `$XDG_CACHE_HOME/jellyfin` if `$XDG_CACHE_HOME` exists
5. `$HOME/.cache/jellyfin`

### Web Directory

This is the directory containing the built files from a [web client](https://github.com/jellyfin/jellyfin-web) release. It is set from the following sources in order of decreasing precedence.

1. Command line option `--webdir`, if specified
2. Environment variable `$JELLYFIN_WEB_DIR`, if specified
3. `<Binary Directory>/jellyfin-web`, where `<Binary Directory>` is the directory containing the Jellyfin executable

:::note

This setting is only used when the server is configured to host the web client. See the `hostwebclient` option in the [Main Configuration Options](#main-configuration-options) section below for additional details.

:::

### Log Directory

This is the directory where the Jellyfin logs will be stored. It is set from the following sources in order of decreasing precedence.

1. Command line option `--logdir`, if specified
2. Environment variable `$JELLYFIN_LOG_DIR`, if specified
3. `<Data Directory>/log`

## Main Configuration

The main server configuration is built upon the ASP .NET [configuration framework](https://learn.microsoft.com/en-us/aspnet/core/fundamentals/configuration/?view=aspnetcore-8.0), which provides a tiered approach to loading configuration. The base directory to locate the configuration files is set using the [configuration directory](#configuration-directory) setting. The configuration sources are as follows, with later sources having higher priority and overwriting the values in earlier sources.

1. **Hard-coded default values**: These defaults are specified in the Jellyfin [source code](https://github.com/jellyfin/jellyfin/blob/master/Emby.Server.Implementations/ConfigurationOptions.cs) and cannot be changed.
2. **Default logging configuration file** (`logging.default.json`): This file should not be modified manually by users. It is reserved by the server to be overwritten with new settings on each new release.
3. **System-specific logging configuration file** (`logging.json`): This is the file you should change if you want to have a custom logging setup. Jellyfin uses the [Serilog](https://serilog.net/) logging framework, and you can read about the configuration options available in their [documentation](https://github.com/serilog/serilog-settings-configuration).

   :::note

   This file can be changed at runtime, which will automatically reload the configuration and apply the changes immediately.

   :::

4. **Environment variables**: The [documentation](https://learn.microsoft.com/en-us/aspnet/core/fundamentals/configuration/?view=aspnetcore-8.0#non-prefixed-environment-variables) provided by Microsoft explains how to set these configuration options via environment variables. Jellyfin uses its own custom `JELLYFIN_` prefix for these variables. For example, to set a value for the `HttpListenerHost:DefaultRedirectPath` setting, you would set a value for the `JELLYFIN_HttpListenerHost__DefaultRedirectPath` environment variable.
5. **Command line options**: Certain command line options are loaded into the configuration system and have the highest priority. The following command line options are mapped to associated configuration options.

   - `--nowebclient` sets the `hostwebclient` configuration setting to false

### Main Configuration Options

This section lists all the configuration options available and explains their function.

| Key                      | Default Value                          | Description                                                                                                                                                             |
| ------------------------ | -------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `hostwebclient`          | `True`                                 | Set to `True` if the server should host the web client.                                                                                                                 |
| `FFmpeg:probesize`       | `"1G"`                                 | Value to set for the FFmpeg `probesize` format option. See the FFmpg [documentation](https://ffmpeg.org/ffmpeg-formats.html#Format-Options) for more details.           |
| `FFmpeg:analyzeduration` | `"200M"`                               | The value to set for the FFmpeg `analyzeduration` format option. See the FFmpg [documentation](https://ffmpeg.org/ffmpeg-formats.html#Format-Options) for more details. |
| `PublishedServerUrl`     | Server Url based on primary IP address | The Server URL to publish in udp Auto Discovery response.                                                                                                               |

## Database

:::danger

The options below are for advanced users only.

A wrong value can corrupt the database. Back up the database before you change any option here.

These options are not part of the stable API. Jellyfin can change or remove them in any release. Jellyfin does not migrate the values you set.

:::

By default, Jellyfin stores its library metadata in a SQLite database (`<Data Directory>/jellyfin.db`) in the [data directory](#data-directory). Set the `path` custom database option to use a different database file. Since 10.11 the SQLite provider can be tuned through a `database.xml` file in the [configuration directory](#configuration-directory). This file is optional. If it is missing, the built in defaults are used.

Most installs keep the defaults. These options exist for administrators of very large libraries who investigate slow metadata queries (see [jellyfin/jellyfin#17405](https://github.com/jellyfin/jellyfin/issues/17405)).

### database.xml

```xml
<?xml version="1.0" encoding="utf-8"?>
<DatabaseConfigurationOptions xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema">
  <DatabaseType>Jellyfin-SQLite</DatabaseType>
  <LockingBehavior>NoLock</LockingBehavior>
  <CustomProviderOptions>
    <Options>
      <!-- 256 MiB: negative cache_size values specify KiB -->
      <CustomDatabaseOption>
        <Key>cacheSize</Key>
        <Value>-262144</Value>
      </CustomDatabaseOption>
    </Options>
  </CustomProviderOptions>
</DatabaseConfigurationOptions>
```

Each knob is a `CustomDatabaseOption` with a `Key` and a `Value` child element. The available keys:

| Key                 | Default            | Description                                                                                                             |
| ------------------- | ------------------ | ----------------------------------------------------------------------------------------------------------------------- |
| `path`              | `<Data Directory>/jellyfin.db` | SQLite database file path.                                                                                             |
| `cacheSize`         | unset              | SQLite `cache_size`, applied per connection. A positive value is a page count. A negative value is a size in KiB, so `-262144` is about 256 MiB. See the [SQLite documentation](https://www.sqlite.org/pragma.html#pragma_cache_size). |
| `lockingmode`       | `NORMAL`           | SQLite `locking_mode`.                                                                                                   |
| `journalsizelimit`  | `134217728`        | SQLite `journal_size_limit` in bytes.                                                                                    |
| `tempstoremode`     | `2`                | SQLite `temp_store` (`2` is memory).                                                                                     |
| `syncmode`          | `1`                | SQLite `synchronous` (`1` is NORMAL).                                                                                    |
| `pooling`           | `True`             | Enable connection pooling.                                                                                              |
| `command-timeout`   | `60`               | Command timeout in seconds.                                                                                              |

Any additional PRAGMA can be set by prefixing the key with `#PRAGMA:`, for example:

```xml
<CustomDatabaseOption>
  <Key>#PRAGMA:mmap_size</Key>
  <Value>268435456</Value>
</CustomDatabaseOption>
```

### Cache size and large libraries

Some users report that a higher `cacheSize` speeds up broad metadata queries on very large libraries. Other users see no change.

Query speed depends on many things. Storage speed, free memory, CPU and the library contents all affect it. A higher `cacheSize` is not a general recommendation.

To test `cacheSize` on your server, raise the value in steps and measure each step. The value applies per connection, so keep it well inside the memory available to Jellyfin. If you leave `cacheSize` unset, SQLite uses its own default.

## Fonts

Jellyfin uses fonts to render text in many places.

### Server Side System Fonts

The system fonts installed on the server are used for burning in subtitles and rendering cover images. How to install them depends on the operating system or if a container is being used.

### Client Side System Fonts

The system fonts installed on the client devices are used to display the text in the client interface as well as render subtitles for some clients. How to install them depends on the operating system.

### Fallback Fonts

The `Fallback Fonts` installed on the server are loaded up by the web client to render ASS subtitles. They will be used if no other existing fonts (such as MKV attachments or client-side fonts) can be used to render certain glyphs, such as CJK characters, instead of displaying an empty "tofu" block.

This setting can be set to a folder on the server containing fonts for this purpose. These fonts are limited to a total size of 20 MB, since all of them will be always preloaded in the browser, regardless of whether they'll be needed or not. Lightweight formats optimized for web like woff2 are recommended. A tool to convert normal TrueType (`.ttf`) and OpenType (`.otf`) fonts to woff2 can be found [in their repo](https://github.com/google/woff2).

### Downloading Fonts

There are many fonts available online. [Google Fonts](https://fonts.google.com/) is a good place to download fonts for most languages.

---

<!-- source: general/administration/storage.md -->

# Storage

Jellyfin is designed to directly read media from the filesystem. A network storage device that is using samba or NFS must be directly mounted to the OS. The Jellyfin database should also be stored locally and not on a network storage device.

:::caution
There are [scheduled maintenance tasks](/docs/general/server/tasks) which remove items from your library if triggered while your media storage is unavailable.
:::

## NFS

In case you encounter performance issues where files take a long time to start playing while using NFSv3, you might be running in an issue with .NET locking without NFSv3 having locking enabled.

To solve this, you have the following options:

- Disable .NET locking using DOTNET_SYSTEM_IO_DISABLEFILELOCKING (introduced in .NET 6).
- Disable locking for the mount using the nolock option.
- Enable the lock service.
- Use NFSv4 which has built-in lock support.

## Docker and VMs

A database for a moderate-sized library can grow anywhere from 10 to 100 GB.

The [transcoding](/docs/general/post-install/transcoding) folder typically requires about the same amount of space as the original media when transcoded at an equivalent bitrate. For example, a single 50 GB Blu-ray remux might consume as much as ~60 GB or as little as ~15 GB after transcoding. If the transcoding folder shares the same storage as the database, this should be accounted for to avoid any problems.

## Cloud Storage Providers

[rclone](https://rclone.org/downloads/) is a popular choice for integrating cloud storage with a Jellyfin Server. rclone is supported on most operating systems. To combine local and cloud filesystems, rclone can be paired with another program such as [mergerfs](https://github.com/trapexit/mergerfs).

When using cloud storage, it is recommended to disable image extraction as it requires downloading the entire file.

## MergerFS

MergerFS isn't meant for everything, [see here](https://github.com/trapexit/mergerfs#what-should-mergerfs-not-be-used-for) for more.

- rclone recommended [config](https://forum.rclone.org/t/my-best-rclone-config-mount-for-plex/7441).

To modify and examine your mergerfs mount, here's a quick [guide](https://zackreed.me/mergerfs-neat-tricks).

## Filesystem Considerations

For certain filesystems, optimizations are highly recommended for acceptable performance.

### ZFS

Whilst development is being done on further database providers, in the current implementation of Jellyfin Server, the database uses SQLite. ZFS uses a default record size of `128 K`. This is sub-optimal for the SQLite database.

Ideally, you should use a record size of `4 K` or `8 K` on the dataset that contains your Jellyfin Server SQLite database. This is easily configured when running Jellyfin Server within a Docker container as you are able to easily change bind mounts and can set various datasets for each path as appropriate.

The record size for your media file dataset(s) must not be using `4 K` or `8 K`, otherwise you will likely encounter performance issues as your database scales.

For ZFS datasets containing large media files (i.e., not the dataset containing the Jellyfin Server SQLite database), a record size of `1 M` is likely appropriate for optimal performance.

Note that changing the record size on an existing ZFS dataset will not change the existing data within it, meaning performance will not be any different for anything but newly-written changes into the dataset. As such, it is recommended to rewrite your data into the dataset to take advantage of the change in record size; otherwise, the configuration change will not yield the expected change in performance.

As ZFS snapshots can use a lot of storage over time without a sensible `destroy` schedule, there may be a temptation to keep your data on a mechanical drive instead of an SSD. Do not use ZFS-formatted mechanical drives to store your Jellyfin Server data (everything except your media files), as this will result in poor performance. An SSD is strongly recommended.

For SQLite tuning options such as the `cacheSize` setting that may help large libraries, see the [Database section](/docs/general/administration/configuration#database) of the Configuration page.

---

<!-- source: general/installation/_container-docker-cli.md -->

<!-- markdownlint-disable MD041 -->

[Docker](https://www.docker.com/) allows you to run containers on Linux, Windows and MacOS.

The basic steps to create and run a Jellyfin container using Docker are as follows.

1. Follow the [official installation guide to install Docker](https://docs.docker.com/engine/install).

2. Download the latest container image.

   ```sh
   docker pull jellyfin/jellyfin
   ```

3. Create persistent storage for configuration and cache data.

   Either create two directories on the host and use bind mounts:

   ```sh
   mkdir /path/to/config
   mkdir /path/to/cache
   ```

   Or create two persistent volumes:

   ```sh
   docker volume create jellyfin-config
   docker volume create jellyfin-cache
   ```

4. Create and run a container in one of the following ways.

:::note

The default network mode for Docker is bridge mode. Bridge mode will be used if host mode is omitted.
Using host networking (`--net=host`) is optional but required in order to use DLNA.

:::

**Using Docker command line interface:**

```sh
docker run -d \
 --name jellyfin \
 --user uid:gid \
 -p 8096:8096/tcp \
 -p 7359:7359/udp \
 --volume /path/to/config:/config \ # Alternatively --volume jellyfin-config:/config
 --volume /path/to/cache:/cache \ # Alternatively --volume jellyfin-cache:/cache
 --mount type=bind,source=/path/to/media,target=/media \
 --restart=unless-stopped \
 jellyfin/jellyfin
```

Bind Mounts are needed to pass folders from the host OS to the container OS whereas volumes are maintained by Docker and can be considered easier to backup and control by external programs.
For a simple setup, it's considered easier to use Bind Mounts instead of volumes.
Multiple media libraries can be bind mounted if needed:

```sh
--mount type=bind,source=/path/to/media1,target=/media1
--mount type=bind,source=/path/to/media2,target=/media2,readonly
...etc
```

Custom [server-side system fonts](/docs/general/administration/configuration/#server-side-system-fonts) directory can be optionally bind mounted in order to use these fonts during transcoding with subtitle burn-in:

```sh
--mount type=bind,source=/path/to/fonts,target=/usr/local/share/fonts/custom,readonly
```

A directory of [fallback fonts](/docs/general/administration/configuration/#fallback-fonts) can be mounted as well. In this case, you will have to set the directory of fallback fonts to `/fallback_fonts` in Jellyfin server settings panel:

```sh
--mount type=bind,source=/path/to/fallback/fonts,target=/fallback_fonts,readonly
```

---

<!-- source: general/installation/_container-docker-compose.md -->

<!-- markdownlint-disable MD041 -->

Create a `docker-compose.yml` file like the following.

```yml
services:
  jellyfin:
    image: jellyfin/jellyfin
    container_name: jellyfin
    # Optional - specify the uid and gid you would like Jellyfin to use instead of root
    user: uid:gid
    ports:
      - 8096:8096/tcp
      - 7359:7359/udp
    volumes:
      - /path/to/config:/config
      - /path/to/cache:/cache
      - type: bind
        source: /path/to/media
        target: /media
      - type: bind
        source: /path/to/media2
        target: /media2
        read_only: true
      # Optional - extra fonts to be used during transcoding with subtitle burn-in
      - type: bind
        source: /path/to/fonts
        target: /usr/local/share/fonts/custom
        read_only: true
    restart: 'unless-stopped'
    # Optional - alternative address used for autodiscovery
    environment:
      - JELLYFIN_PublishedServerUrl=http://example.com
    # Optional - may be necessary for docker healthcheck to pass if running in host network mode
    extra_hosts:
      - 'host.docker.internal:host-gateway'
```

Then while in the same folder as the `docker-compose.yml` run:

```sh
docker compose up
```

To run the container in background add `-d` to the above command.

You can learn more about using Docker by [reading the official Docker documentation](https://docs.docker.com/).

---

<!-- source: general/installation/container.md -->

# Container

<!-- markdownlint-disable MD036 no-emphasis-as-heading -->

## Container images

Official container image: `jellyfin/jellyfin` [![jellyfin Docker Pull Count](https://img.shields.io/docker/pulls/jellyfin/jellyfin.svg)](https://hub.docker.com/r/jellyfin/jellyfin).  
This image is also published on the GitHub Container Registry: `ghcr.io/jellyfin/jellyfin`.

LinuxServer.io image: `linuxserver/jellyfin` [![linuxserver jellyfin Docker Pull Count](https://img.shields.io/docker/pulls/linuxserver/jellyfin.svg)](https://hub.docker.com/r/linuxserver/jellyfin).

hotio image: `ghcr.io/hotio/jellyfin`.

Jellyfin distributes official container images on [Docker Hub](https://hub.docker.com/r/jellyfin/jellyfin/) and the [GitHub Container Registry](https://ghcr.io/jellyfin/jellyfin) for multiple architectures.
These images are based on Debian and [built directly from the Jellyfin source code](https://github.com/jellyfin/jellyfin-packaging/blob/master/docker/Dockerfile).

Several tags are available tracking different builds and [version](/docs/general/contributing/release-procedure/#versioning) levels.

- `latest` always tracks the latest stable release, including through major and minor version bumps
- `X` (e.g. `10`) tracks the major version, e.g. the latest 10.Y.Z
- `X.Y` (e.g. `10.11`) tracks the minor version, e.g. the latest 10.11.Z
- `X.Y.Z` (e.g. `10.11.0`) tracks a specific release
- `X.Y.Z.YYYYMMDD-HHMMSS` (e.g. `10.11.0.20251020-004604`) tracks a specific packaging build

Additionally, there are several third parties providing unofficial container images, including the [LinuxServer.io](https://www.linuxserver.io/) ([Dockerfile](https://github.com/linuxserver/docker-jellyfin/blob/master/Dockerfile)) project and [hotio](https://github.com/hotio) ([Dockerfile](https://github.com/hotio/jellyfin/blob/release/linux-amd64.Dockerfile)), which offer images based on Ubuntu and the official Jellyfin Ubuntu binary packages.

## Installation Instructions

:::warning

If you wish to use [Windows](/docs/general/installation/windows) or [macOS](/docs/general/installation/macos), please install Jellyfin natively instead.

While it is possible to run Jellyfin in a Container on a Windows or macOS host, it is NOT supported. Some features are known to be broken when running in a Container on platforms other than Linux, Notably:

- Hardware Accelerated Transcoding
- [Scanning on macOS in Docker](https://github.com/jellyfin/jellyfin/issues/13093)

You WILL NOT receive any support for running Jellyfin in a Container on platforms other than Linux.

:::

Replace `uid:gid` if you want to run jellyfin as a specific user/group. Exclude the `user` argument entirely if you want to use the default user.

import Tabs from '@theme/Tabs';
import TabItem from '@theme/TabItem';
import DockerCli from './\_container-docker-cli.md';
import DockerCompose from './\_container-docker-compose.md';
import Podman from './\_container-podman.md';

<Tabs queryString="method">
<TabItem value="docker-cli" label="Docker">

<DockerCli />

</TabItem>
<TabItem value="docker-compose" label="Docker Compose" default>

<DockerCompose />

</TabItem>
<TabItem value="podman" label="Podman">

<Podman />

</TabItem>
</Tabs>

---

<!-- source: general/post-install/networking/8_reverse-proxy/apache.md -->

# Apache

"The [Apache HTTP Server Project](https://httpd.apache.org/) is an effort to develop and maintain an open-source HTTP server for modern operating systems including UNIX and Windows. The goal of this project is to provide a secure, efficient and extensible server that provides HTTP services in sync with the current HTTP standards."

```conf
<VirtualHost *:80>
    ServerName DOMAIN_NAME

    # Comment to prevent HTTP to HTTPS redirect
    Redirect permanent / https://DOMAIN_NAME/

    ErrorLog /var/log/apache2/DOMAIN_NAME-error.log
    CustomLog /var/log/apache2/DOMAIN_NAME-access.log combined
</VirtualHost>

# If you are not using a SSL certificate, replace the 'redirect'
# line above with all lines below starting with 'Proxy'
<IfModule mod_ssl.c>
<VirtualHost *:443>
    ServerName DOMAIN_NAME
    # This folder exists just for certbot (You may have to create it, chown and chmod it to give apache permission to read it)
    DocumentRoot /var/www/html/jellyfin/public_html

    ProxyPreserveHost On

    # Letsencrypt's certbot will place a file in this folder when updating/verifying certs
    # This line will tell apache to not to use the proxy for this folder.
    ProxyPass "/.well-known/" "!"

    # Tell Jellyfin to forward requests that came from TLS connections
    RequestHeader set X-Forwarded-Proto "https"
    RequestHeader set X-Forwarded-Port "443"

    # Apache should be able to know when to change protocols (between WebSocket and HTTP)
    RewriteEngine On
    RewriteCond %{HTTP:Upgrade} =websocket
    RewriteRule /(.*) ws://SERVER_IP_ADDRESS:8096/socket/$1 [P,L]
    RewriteCond %{HTTP:Upgrade} !=websocket
    RewriteRule /(.*) http://SERVER_IP_ADDRESS:8096/$1 [P,L]

    # Sometimes, Jellyfin requires clients to empty their cache to display and function correctly.
    # This header tells clients not to keep any cache and is quite strict on that.
    # This might also fix some syncplay issues (#5485 and #8140 @ https://github.com/jellyfin/jellyfin-web/issues/)
    # Header set Cache-Control "no-store, no-cache, must-revalidate, max-age=0"

    SSLEngine on
    # Ensure you use the fullchain certificate (not only the leaf certificate) so clients like Android can verify the chain
    SSLCertificateFile /etc/letsencrypt/live/DOMAIN_NAME/fullchain.pem
    SSLCertificateKeyFile /etc/letsencrypt/live/DOMAIN_NAME/privkey.pem
    Protocols h2 http/1.1

    # Enable only strong encryption ciphers and prefer versions with Forward Secrecy
    SSLCipherSuite HIGH:RC4-SHA:AES128-SHA:!aNULL:!MD5
    SSLHonorCipherOrder on

    # Disable insecure SSL and TLS versions
    SSLProtocol all -SSLv2 -SSLv3 -TLSv1 -TLSv1.1

    ErrorLog /var/log/apache2/DOMAIN_NAME-error.log
    CustomLog /var/log/apache2/DOMAIN_NAME-access.log combined
</VirtualHost>
</IfModule>
```

If you encounter errors, you may have to enable `mod_proxy`, `mod_ssl`, `proxy_wstunnel`, `http2`, `headers` and `remoteip` support manually.

```bash
sudo a2enmod proxy proxy_http ssl proxy_wstunnel remoteip http2 headers
```

## Apache with Subpath (example.org/jellyfin)

When connecting to server from a client application, enter `http(s)://DOMAIN_NAME/jellyfin` in the address field.

Set the [base URL](../index.md#base-url) field in the Jellyfin server. This can be done by navigating to the Admin Dashboard -> Networking -> Base URL in the web client. Fill in this box with `/jellyfin` and click Save. The server will need to be restarted before this change takes effect.

:::caution

HTTP is insecure. The following configuration is provided for ease of use only. If you are planning on exposing your server over the Internet you should setup HTTPS. [Let's Encrypt](https://letsencrypt.org/getting-started/) can provide free TLS certificates which can be installed easily via [certbot](https://certbot.eff.org/).

:::

The following configuration can be saved in `/etc/httpd/conf/extra/jellyfin.conf` and included in your vhost.

```conf
# Jellyfin hosted on http(s)://DOMAIN_NAME/jellyfin
<Location /jellyfin/socket>
    ProxyPreserveHost On
    ProxyPass "ws://127.0.0.1:8096/jellyfin/socket"
    ProxyPassReverse "ws://127.0.0.1:8096/jellyfin/socket"
</Location>
<Location /jellyfin>
    ProxyPass "http://127.0.0.1:8096/jellyfin"
    ProxyPassReverse "http://127.0.0.1:8096/jellyfin"
</Location>
```

---

<!-- source: general/post-install/networking/8_reverse-proxy/caddy.md -->

# Caddy

:::note

For HTTP/3 support, ensure UDP port 443 is forwarded/opened on your firewall, as HTTP/3 uses UDP.
:::

"[Caddy](https://caddyserver.com/), sometimes clarified as the Caddy web server, is an open source, HTTP/2-enabled web server written in Go. It uses the Go standard library for its HTTP functionality." - [Wikipedia](<https://en.wikipedia.org/wiki/Caddy_(web_server)>)

You can reverse proxy to Jellyfin either with or without a config file, and either method offers automatic HTTPS if you want to use your public domain name.

**If you want HTTPS, make sure your domain name's A/AAAA records are pointed at your public IP address.**

If you aren't familiar with Caddy yet, check out its [Getting Started](https://caddyserver.com/docs/getting-started) guide.

:::caution

There are a some guides that have a Caddyfile which includes a `tls` section with the DNS provider's API key as shown in the following example.

```Caddyfile
example.com {
    reverse_proxy 127.0.0.1:8096
    // highlight-start
    tls {
        dns <DNS Provider> <API Token>
    }
    // highlight-end
}
```

Please proceed with caution when using this option:

- This will **NOT** automatically update your DNS records if you have a dynamic IP.
- This is **NOT** required for automatic HTTPS to work in most cases.
- Misconfiguration can lead to **compromised domains and/or accounts**.
- API keys should only be granted the least permissions required for the application to function.

Please read the [Let's Encrypt documentation](https://letsencrypt.org/docs/challenge-types/) for more info.
:::

### One-liners

The easiest way to reverse proxy to Jellyfin is with the `reverse-proxy` command:

If you have:

- permission to bind to low ports, and
- a public domain name's DNS records pointed at your machine,

then you can serve over HTTPS easily:

```bash
caddy reverse-proxy --from example.com --to 127.0.0.1:8096
```

You will see Caddy provision a TLS certificate for your site and if it succeeds, you can then access your Jellyfin server over HTTPS with your domain name.

### Caddyfile

If you want to use a config file, create a file called `Caddyfile` for the configuration.
The following config is equivalent to the command above.

```txt
example.com

reverse_proxy 127.0.0.1:8096
```

### Subpath

You can serve Jellyfin only at a particular base path and not proxy all other requests.

To do this, first configure Jellyfin to use a base path.
If you already have access to the web interface, go to `Admin > Networking` and enter a path like `/jellyfin` in the Base URL field.
If not, you may instead go to `<Configuration Directory>/network.xml` and modify the value of `<BaseUrl>` according to your needs. For information on the directory location, please consult the [configuration documentation](/docs/general/administration/configuration#configuration-directory).
You might have to restart the Jellyfin server for this to take effect.
Then simply give the `reverse_proxy` directive a path matcher. The path should be the same as the `Base URL` you entered into Jellyfin's settings. The following example is for a server that is accessible at `example.com/jellyfin`.

```txt
example.com

redir /jellyfin /jellyfin/
reverse_proxy /jellyfin/* 127.0.0.1:8096
```

With that config, Caddy will only proxy requests that start with `/jellyfin/`.
Note the trailing slash - that is optional, but recommended.

---

<!-- source: general/post-install/networking/8_reverse-proxy/haproxy.md -->

# HAProxy

> **Note:** For HTTP/3 support, ensure UDP port 443 is forwarded/opened on your firewall, as HTTP/3 uses UDP.

"[Haproxy](https://www.haproxy.com/) is a free, open source software that provides a high availability load balancer and proxy server for TCP and HTTP-based applications that spreads requests across multiple servers.[1] It is written in C[2] and has a reputation for being fast and efficient (in terms of processor and memory usage)." - [Wikipedia](https://en.wikipedia.org/wiki/HAProxy)

```txt
frontend jellyfin_proxy
    bind *:80

# Note that haproxy requires you to concatenate the fullchain certificate (not only the leaf certificate) and key into a single file
# Uncomment the appropriate lines after you have acquired a SSL Certificate
#
#  HAProxy <1.7
#    bind *:443 ssl crt /etc/ssl/DOMAIN_NAME.pem
#
#  HAProxy >1.8
#    bind *:443 ssl crt /etc/ssl/DOMAIN_NAME.pem alpn h2,http/1.1
#    redirect scheme https if !{ ssl_fc }
#
# Uncomment these lines to allow LetsEncrypt authentication
#    acl letsencrypt_auth path_beg /.well-known/acme-challenge/
#    use_backend letsencrypt if letsencrypt_auth

    acl jellyfin_server hdr(host) -i DOMAIN_NAME
    use_backend jellyfin if jellyfin_server

backend jellyfin
    option httpchk
    option forwardfor
    http-check send meth GET uri /health
    http-check expect string Healthy
    server jellyfin SERVER_IP_ADDRESS:8096

# Uncomment these lines to allow LetsEncrypt authentication
#
#backend letsencrypt
#    server letsencrypt 127.0.0.1:8888
```

---

<!-- source: general/post-install/networking/8_reverse-proxy/index.md -->

# Reverse Proxy

A proxy server is meant to catch and forward outgoing traffic. A reverse proxy does the same, but for incoming network traffic.
It can serve as an entry point to various services and will internally forward the traffic to your service.

This opens the ability to do rule specific routing, for example subdomain routing, ip geoblocking, ratelimits or url forwarding.
It is also possible to centralize DNS and SSL management on the reverse proxy, streamlining all routing-wise configuration.

Additionally, reverse proxies offer extended access logging, so it is always clear who, when and where a network request came from and went to.

## Running Jellyfin Behind a Reverse Proxy

Important things to note when using Jellyfin behind a reverse proxy.

### Logging

Be careful when logging requests with your reverse proxy. Jellyfin sometimes sends authentication information as part of the URL (e.g. `api_key` parameter), so logging the full request path can expose secrets to your logfile.
We recommend that you either protect your logfiles or do not log full request URLs or censor sensitive data from the logfile.
Our [proxy guides](./index.md#guides) include examples on how to censor sensitive information from a logfile.

### Forwarded-For Headers

When traffic is forwarded through a reverse proxy, Jellyfin sees the proxy’s IP address rather than the client’s.
This introduces potential security risks and can also break compatibility, since Jellyfin will not be able to differentiate between local and remote connections.
Therefore, if set up incorrectly, all limitations for external access will not work.

Therefore, **the IP address(es) of your reverse proxy must be configured under “Known Proxies”** in Jellyfin’s Network settings.
This allows Jellyfin to respect the `X-Forwarded-For`, `X-Forwarded-Proto`, and `X-Forwarded-Host` headers and use the associated value as the source IP address. By default, Jellyfin will discard all forwarded-for headers that do not originate from a "known Proxy". This is so that malicious devices will not be able to hide their IP address by providing a forwarded-for header.

This assumes that the reverse proxy is set up to include this header, which is not always the case by default.
If issues with source IP forwarding appear, this should be checked.

### Websockets

Jellyfin makes use of Websockets for various things. Not all reverse proxies allow this by default. It is important to make sure Websockets are allowed for your Jellyfin server.

## Guides

We recommend using [Caddy](https://caddyserver.com/) for its ease of use, especially with https. We provide a [guide](./caddy/) for configuring Caddy with Jellyfin.

If you do not want to use Caddy, some other popular options for reverse proxy systems are [Nginx](https://www.nginx.com), [Traefik](https://traefik.io), [Haproxy](https://www.haproxy.com) and [Apache](https://httpd.apache.org). Note that these have a greater learning curve than the recommended reverse proxy Caddy. You can find respective guides here:

- [Nginx](./nginx.md)
- [Traefik](./traefik.md)
- [HAProxy](./haproxy.md)
- [Apache](./apache.md)

While not a reverse proxy, Let's Encrypt can be used independently or with a reverse proxy to provide SSL certificates.

- [Let's Encrypt](../9_advanced/letsencrypt.md)

When following these guides, be sure to replace the following variables with your information.

- `DOMAIN_NAME`: Your public domain name to access Jellyfin on (e.g. jellyfin.example.com)
- `example.com`: The domain name Jellyfin services will run under (e.g. example.com)
- `SERVER_IP_ADDRESS`: The IP address of your Jellyfin server (if the reverse proxy is on the same server use 127.0.0.1)

In addition, the examples are configured for use with Let's Encrypt certificates. If you have a certificate from another source, change the SSL configuration from `/etc/letsencrypt/DOMAIN_NAME/` to the location of your certificate and key.

Ports 80 (TCP) and 443 (TCP) need to be opened on your router and firewall. (pointing to the proxy server)
For HTTP/3 support (QUIC), also forward/open UDP port 443.

---

<!-- source: general/post-install/networking/8_reverse-proxy/nginx.md -->

# Nginx

"[Nginx](https://www.nginx.com/) (pronounced "engine X") is a web server which can also be used as a reverse proxy, load balancer, mail proxy and HTTP cache. The software was created by Igor Sysoev and first publicly released in 2004.[9] A company of the same name was founded in 2011 to provide support and Nginx plus paid software." - [Wikipedia](https://en.wikipedia.org/wiki/Nginx)

## Nginx from a subdomain (jellyfin.example.org)

Create the file `/etc/nginx/sites-available/jellyfin` which will forward requests to Jellyfin. After you've finished, you will need to symlink this file to /etc/nginx/sites-enabled and then reload nginx. This example assumes you've already acquired certifications as documented in our [Let's Encrypt](https://jellyfin.org/docs/general/networking/letsencrypt#nginx) guide.

Note that a server listening on http port 80 is required for the Certbot / Let's Encrypt certificate renewal process.

### HTTPS config example

```config
server {
    # Nginx versions prior to 1.25
    #listen 443 ssl http2;
    #listen [::]:443 ssl http2;

    # Nginx versions 1.25+
    listen 443 ssl;
    listen [::]:443 ssl;
    http2 on;

    server_name jellyfin.example.org;

    ## The default `client_max_body_size` is 1M, this might not be enough for some posters, etc.
    client_max_body_size 20M;

    # Comment next line to allow TLSv1.0 and TLSv1.1 if you have very old clients
    ssl_protocols TLSv1.3 TLSv1.2;

    # Ensure you use the fullchain certificate (not only the leaf certificate) so clients like Android can verify the chain
    ssl_certificate /etc/letsencrypt/live/example.org/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/example.org/privkey.pem;
    include /etc/letsencrypt/options-ssl-nginx.conf;
    ssl_dhparam /etc/letsencrypt/ssl-dhparams.pem;
    ssl_trusted_certificate /etc/letsencrypt/live/example.org/chain.pem;

    # use a variable to store the upstream proxy
    set $jellyfin 127.0.0.1;

    # Security / XSS Mitigation Headers
    add_header X-Content-Type-Options "nosniff";

    # Permissions policy. May cause issues with some clients
    add_header Permissions-Policy "accelerometer=(), ambient-light-sensor=(), battery=(), bluetooth=(), camera=(), clipboard-read=(), display-capture=(), document-domain=(), encrypted-media=(), gamepad=(), geolocation=(), gyroscope=(), hid=(), idle-detection=(), interest-cohort=(), keyboard-map=(), local-fonts=(), magnetometer=(), microphone=(), payment=(), publickey-credentials-get=(), serial=(), sync-xhr=(), usb=(), xr-spatial-tracking=()" always;

    # Content Security Policy
    # See: https://developer.mozilla.org/en-US/docs/Web/HTTP/CSP
    # Enforces https content and restricts JS/CSS to origin
    # External Javascript (such as cast_sender.js for Chromecast) must be whitelisted.
    add_header Content-Security-Policy "default-src https: data: blob: ; img-src 'self' https://* ; style-src 'self' 'unsafe-inline'; script-src 'self' 'unsafe-inline' 'wasm-unsafe-eval' https://www.gstatic.com https://www.youtube.com blob:; worker-src 'self' blob:; connect-src 'self'; object-src 'none'; font-src 'self'";

    location / {
        # Proxy main Jellyfin traffic
        proxy_pass http://$jellyfin:8096;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_set_header X-Forwarded-Protocol $scheme;
        proxy_set_header X-Forwarded-Host $http_host;

        # Disable buffering when the nginx proxy gets very resource heavy upon streaming
        proxy_buffering off;
    }

    location /socket {
        # Proxy Jellyfin Websockets traffic
        proxy_pass http://$jellyfin:8096;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_set_header X-Forwarded-Protocol $scheme;
        proxy_set_header X-Forwarded-Host $http_host;
    }
}

server {
    listen 80;
    listen [::]:80;
    server_name jellyfin.example.org;
    return 301 https://$host$request_uri;
}
```

## Extra Nginx Configurations

### Censor sensitive information in logs

This censors any 'api_key' or 'ApiKey' URL parameter from the logfile.

```conf
#Must be in HTTP block
log_format stripsecrets '$remote_addr $host - $remote_user [$time_local] '
                    '"$secretfilter" $status $body_bytes_sent '
                    '$request_length $request_time $upstream_response_time '
                    '"$http_referer" "$http_user_agent"';

map $request $secretfilter {
    ~*^(?<prefix1>.*[\?&]api_key=)([^&]*)(?<suffix1>.*)$  "${prefix1}***$suffix1";
    ~*^(?<prefix1>.*[\?&]ApiKey=)([^&]*)(?<suffix1>.*)$  "${prefix1}***$suffix1";
    default                                               $request;
}

#Must be inside server block
#Insert into all servers where you want filtering (e.g HTTP + HTTPS block)
access_log /var/log/nginx/access.log stripsecrets;
```

---

<!-- source: general/post-install/networking/8_reverse-proxy/traefik.md -->

# Traefik

[Traefik](https://traefik.io/) is a modern HTTP reverse proxy and load balancer that makes deploying microservices easy. Traefik integrates with your existing infrastructure components (ie: Docker) and generally configures itself dynamically as services are added or removed.

This document provides a complete configuration of Traefik v2.x and Jellyfin. It uses a number of files including a `docker-compose.yml` file, `traefik.toml` (your Traefik static configuration), `traefik-provider.toml` (a file-based provider for Traefik), `traefik.log` (an optional log file), `.env` (the environment which may be needed for your ACME/LetsEncrypt providers), and `acme.json` (the state data for your ACME/LetsEncrypt certificate). The files should all be created in the **same** directory. Alternately, alter the paths in the volume section of the `traefik` service in `docker-compose.yml`. You can optionally jam some of the traefik.toml file into labels for the traefik service in `docker-compose.yml`, however this method is much clearer and easier to comment.

:::note

Ensure you enable some basic firewall or auth protection for Traefik or disable its dashboard. If you do not, your dashboard may be accessible from the internet. Pay attention to accessibility via IPv6, as even systems on an internal home network may be directly accessible over IPv6. See [api-insecure](https://docs.traefik.io/operations/api/#insecure) for more details on securing the dashboard.

:::

:::note

Traefik has many options for the configuration of LetsEncrypt using your choice of challenges. If your server is accessible from the Internet via port 80 or 443, you can use the HTTP-01 or TLS-ALPN-01 challenges. If so, the certificatesresolvers.leresolver.acme.httpchallenge.entrypoint must be reachable by Let's Encrypt through port 80/443. You can also use a DNS-01 challenge via one of the available [providers](https://docs.traefik.io/https/acme/#providers). Configuration is beyond the scope of this guide. This guide can use both HTTP-01 and DNS-01 by commenting or uncommenting the various blocks. You are most likely to use HTTP-01 unless you have full access to your DNS configuration. The configuration below uses RFC2136 (as set by certificatesresolvers.leresolver.acme.dnsChallenge of `traefik.toml`) and the variables for that provider are shown in the `.env` file as a formatting guide. See provider documentation and comments about configuration of your ACME provider of choice, or change the configuration to HTTP-01 in `traefik.toml`'s comments.

:::

The configuration below creates a Traefik v2.x installation with access at entryPoint ports 80 (labelled 'http'), 443 (labeled 'https'), and 9999 (labeled 'secure'). Unrelated to this Jellyfin configuration, it redirects all traffic from http (port 80) to https (port 443) to ensure all data is encrypted. As for Jellyfin, it makes the service accessible without a path on the secure entry point. This configuration is intended to be used as a starting point and some adaptation is likely required for your configuration. If you want Jellyfin to be accessible without using a port (using the default https port), simply change 'secure' to 'https' in `docker-compose.yml` where indicated and remove the ':9999' from the SSLHost parameter. If you want Jellyfin to be accessible with a path, simply add the PathPrefix (i.e. '/jellyfin') and see the note near the end of this document about configuring Jellyfin.

## docker-compose.yml

```yml
services:
  traefik:
    container_name: traefik
    image: traefik:chevrotin # the chevrotin tag refers to v2.2.x
    restart: unless-stopped
    volumes:
      # So that Traefik can listen to the Docker events (read-only)
      - /var/run/docker.sock:/var/run/docker.sock:ro
      # TOML Configuration with global options
      - /srv/traefik.toml:/traefik.toml
      # Configuration for the file provider (needed for host networking and default TLS Options)
      - /srv/traefik-provider.toml:/traefik-provider.toml
      # LetsEncrypt ACME Configuration
      - /srv/acme.json:/acme.json
      # Log File (optional)
      - /srv/traefik.log:/traefik.log
    ports:
      # The Web UI (enabled by --api.insecure=true in traefik.toml)
      - 8080:8080
      # The Available Ports (forward your router's incoming ports to the ports on the host)
      - 80:80
      - 443:443
      - 9999:9999
    env_file: .env

  jellyfin:
    image: jellyfin/jellyfin
    container_name: 'jellyfin'
    user: 1000:1000
    group_add: # by id as these may not exist within the container. Needed to provide permissions to the VAAPI Devices
      - '107' #render
      - '44' #video
    # Network mode of 'host' exposes the ports on the host. This is needed for DLNA access.
    network_mode: 'host'
    volumes:
      - /path/to/config:/config
      - /path/to/cache:/cache
      # Update this configuration as desired
      - /path/to/media:/media
    restart: always
    devices:
      # VAAPI Devices
      - /dev/dri/renderD128:/dev/dri/renderD128
      - /dev/dri/card0:/dev/dri/card0
    labels:
      - 'traefik.enable=true'
      ## HTTP Router
      #### Entry point where Jellyfin is accessible via
      #### Change secure to https in the line below to have accessible without needing to specify a port and change the SSLHost option below
      - 'traefik.http.routers.jellyfin.entryPoints=secure'
      #### Host or Path where Jellyfin is accessible
      #### Remove (or change) this rule if you'd rather have Jellyfin accessible at a PathPrefix URI
      - 'traefik.http.routers.jellyfin.rule=Host(`HOST_NAME.DOMAIN_NAME`)' # OPTIONAL: && PathPrefix(`/jellyfin`)
      #### Enable TLS with the ACME/LetsEncrypt resolver for HOSTNAME.DOMAIN_NAME
      - 'traefik.http.routers.jellyfin.tls=true'
      - 'traefik.http.routers.jellyfin.tls.certResolver=leresolver'
      - 'traefik.http.routers.jellyfin.tls.domains=HOSTNAME.DOMAIN_NAME'
      ## Middleware
      - 'traefik.http.routers.jellyfin.middlewares=jellyfin-mw'
      #### The customResponseHeaders option lists the Header names and values to apply to the response.
      - 'traefik.http.middlewares.jellyfin-mw.headers.customResponseHeaders.X-Robots-Tag=noindex,nofollow,nosnippet,noarchive,notranslate,noimageindex'
      #### The sslRedirect is set to true, then only allow https requests.
      - 'traefik.http.middlewares.jellyfin-mw.headers.SSLRedirect=true'
      #### The sslHost option is the host name that is used to redirect http requests to https.
      #### This is the exact URL that will be redirected to, so you can remove the :9999 port if using default SSL port
      - 'traefik.http.middlewares.jellyfin-mw.headers.SSLHost=HOST_NAME.DOMAIN_NAME:9999'
      #### Set sslForceHost to true and set SSLHost to forced requests to use SSLHost even the ones that are already using SSL.
      #### Note that this uses SSLHost verbatim, so add the port to SSLHost if you are using an alternate port.
      - 'traefik.http.middlewares.jellyfin-mw.headers.SSLForceHost=true'
      #### The stsSeconds is the max-age of the Strict-Transport-Security header. If set to 0, would NOT include the header.
      - 'traefik.http.middlewares.jellyfin-mw.headers.STSSeconds=315360000'
      #### The stsIncludeSubdomains is set to true, the includeSubDomains directive will be
      #### appended to the Strict-Transport-Security header.
      - 'traefik.http.middlewares.jellyfin-mw.headers.STSIncludeSubdomains=true'
      #### Set stsPreload to true to have the preload flag appended to the Strict-Transport-Security header.
      - 'traefik.http.middlewares.jellyfin-mw.headers.STSPreload=true'
      #### Set forceSTSHeader to true, to add the STS header even when the connection is HTTP.
      - 'traefik.http.middlewares.jellyfin-mw.headers.forceSTSHeader=true'
      #### Set frameDeny to true to add the X-Frame-Options header with the value of DENY.
      - 'traefik.http.middlewares.jellyfin-mw.headers.frameDeny=true'
      #### Set contentTypeNosniff to true to add the X-Content-Type-Options header with the value nosniff.
      - 'traefik.http.middlewares.jellyfin-mw.headers.contentTypeNosniff=true'
      #### Set browserXssFilter to true to add the X-XSS-Protection header with the value 1; mode=block.
      - 'traefik.http.middlewares.jellyfin-mw.headers.customresponseheaders.X-XSS-PROTECTION=1'
      #### The customFrameOptionsValue allows the X-Frame-Options header value to be set with a custom value. This
      #### overrides the FrameDeny option.
      - "traefik.http.middlewares.jellyfin-mw.headers.customFrameOptionsValue='allow-from https://DOMAIN_NAME'"
      ## HTTP Service
      # We define the port here as a port is required, but note that the service is pointing to the service defined in @file
      - 'traefik.http.routers.jellyfin.service=jellyfin-svc@file'
      - 'traefik.http.services.jellyfin-svc.loadBalancer.server.port=8096'
      - 'traefik.http.services.jellyfin-svc.loadBalancer.passHostHeader=true'
      ## Redirection of HTTP on port 9999 to HTTPS on port 9999 (consistent protocol)
      - 'traefik.http.routers.jellyfin-insecure.entryPoints=secure'
      - 'traefik.http.routers.jellyfin-insecure.rule=Host(`HOST_NAME.DOMAIN_NAME`)' # OPTIONAL: && PathPrefix(`/jellyfin`)
      - 'traefik.http.routers.jellyfin-insecure.middlewares=jellyfin-insecure-mw'
      - 'traefik.http.middlewares.jellyfin-insecure-mw.redirectscheme.scheme=https'
      - 'traefik.http.middlewares.jellyfin-insecure-mw.redirectscheme.port=9999' # remove if you are using a default port
      - 'traefik.http.middlewares.jellyfin-insecure-mw.redirectscheme.permanent=false'
      - 'traefik.http.routers.jellyfin-insecure.service=noop@internal'
```

:::caution

TOML files can't support environment variables, so all values must be hard coded.

:::

## traefik.toml

```toml
[log]
  # By default, the level is set to ERROR. Alternative logging levels
  # are DEBUG, PANIC, FATAL, ERROR, WARN, and INFO.
  level = "DEBUG"
  filePath = "/traefik.log"

[docker]
  # Defines a default docker network to use for connections to all
  # containers.  This option can be overridden on a container basis
  # with the traefik.docker.network label.
  network = "traefik"

  # Expose containers by default through Traefik. If set to false,
  # containers that don't have a traefik.enable=true label will be
  # ignored from the resulting routing configuration.
  exposedbydefault = false

[api]
  # Enable the API in insecure mode, which means that the API will be
  # available directly on the entryPoint named traefik. If the entryPoint
  # named traefik is not configured, it will be automatically created on
  # port 8080.
  insecure = true

[providers]
  # Connection to docker host system (docker.sock)
  # Attach labels to your containers and let Traefik do the rest!
  # Traefik works with both Docker (standalone) Engine and Docker Swarm Mode.
  # See: https://docs.traefik.io/providers/docker/
  [providers.docker]
    # Traefik requires access to the docker socket to get its dynamic
    # configuration.
    endpoint = "unix:///var/run/docker.sock"
  [providers.file]
    filename = "/traefik-provider.toml"


# EntryPoints are the network entry points into Traefik. They define
# the port which will receive the packets, and whether to listen for
# TCP or UDP.
# See: https://docs.traefik.io/routing/entrypoints/
# NOTE: If a TLS section (i.e. any of its fields) is defined in your docker-compose.yml file,
# then the default configuration does not apply at all.
[entryPoints]
  # Standard HTTP redirects to HTTPS
  [entryPoints.http]
    address = ":80"
    [entryPoints.http.http]
      [entryPoints.http.http.redirections]
        [entryPoints.http.http.redirections.entrypoint]
          to = "https"
          scheme = "https"
  # Standard HTTPS
  [entryPoints.https]
    address = ":443"
    [entryPoints.https.http.tls]
      certResolver = "leresolver"
      [[entryPoints.https.http.tls.domains]]
        main = "HOST_NAME.DOMAIN_NAME"
        # SANS are any other hostnames which Traefik should obtain a certificate for.
        # If you are using DNS for LetsEncrypt, you can set a wildcard.
        # Include all possible hostnames of this server.
        #sans = ["*.DOMAIN_NAME"]
  # Alternate HTTPS Port (for services - accepts both HTTP and HTTP by not defining a TLS configuration here)
  [entryPoints.secure]
    address = ":9999"

# Enable ACME (Let's Encrypt): automatic SSL.
[certificatesresolvers.leresolver.acme]
  email = "YOU@DOMAIN_NAME"
  storage = "acme.json"
  # Use HTTP-01 ACME challenge
  #[certificatesresolvers.leresolver.acme.httpChallenge]
  #  entryPoint = "http"
  # Use a DNS-01 ACME challenge rather than HTTP-01 challenge.
  # Mandatory for wildcard certificate generation.
  [certificatesresolvers.leresolver.acme.dnsChallenge]
    # Update this to your provider of choice and then ensure necessary variables are in the .env file to support it.
    provider = "rfc2136"
    delayBeforeCheck = 0
    # A DNS server used to check whether the DNS is set up correctly before
    # making the ACME request. Ideally a DNS server that isn't going to cache an old entry.
    resolvers = ["8.8.8.8:53"]

[retry]
```

Due to a [quirk](https://github.com/containous/traefik/issues/5559) in Traefik, you cannot dynamically route to containers when network_mode=host. We have created a static route to the docker host (192.168.1.xx:8096) in `traefik-provider.toml`. The use of host networking (as in this doc) or macvlan are required to use DLNA or an HdHomeRun so it can utilize the multicast network. `traefik-provider.toml` defines the jellyfin-svc@file service which we are pointing the router to in the `docker-compose.yml` file. You can not set a URL in `docker-compose.yml` which is why we set up this service externally. Be sure to update the IP address below to the IP address of the host on the local network (in this case, 192.168.1.xx).

## traefik-provider.toml

```toml
[http]
  [http.services]
    [http.services.jellyfin-svc]
      [[http.services.jellyfin-svc.loadBalancer.servers]]
        url = "http://192.168.1.xx:8096"
# Set secure options by disabling insecure older TLS/SSL versions
# and insecure ciphers. SNIStrict disabled leaves TLS1.0 open.
# If you have problems with older clients, you can may need to relax
# these minimums. This configuration will give you an A+ SSL security
# score supporting TLS1.2 and TLS1.3
[tls.options]
  [tls.options.default]
    sniStrict = true
    minVersion = "VersionTLS12"
    curvePreferences = [
      "secp521r1",
      "secp384r1"
    ]
    cipherSuites = [
      "TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384",
      "TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384",
      "TLS_ECDHE_ECDSA_WITH_CHACHA20_POLY1305",
      "TLS_ECDHE_RSA_WITH_CHACHA20_POLY1305",
      "TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256",
      "TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256",
      "TLS_ECDHE_ECDSA_WITH_AES_128_CBC_SHA256",
      "TLS_ECDHE_RSA_WITH_AES_128_CBC_SHA256"
    ]
    [tls.options.mintls13]
      minVersion = "VersionTLS13"
```

## .env

```bash
RFC2136_NAMESERVER=...
RFC2136_TSIG_ALGORITHM=hmac-sha512.
RFC2136_TSIG_KEY=...
RFC2136_TSIG_SECRET=...
```

Finally, create an empty acme.json and traefik.log file to handle the certificate and log file for any logging

```bash
touch acme.json traefik.log
chmod 600 acme.json traefik.log
```

:::caution

These configurations use DOMAIN_NAME (i.e.: example.com) and HOST_NAME (i.e.: servername) throughout it. You should replace these with your server's name. HOST_NAME.DOMAIN_NAME refers to the machine itself (ie: servername.example.com). Don't forget to update `traefik.toml`'s YOU@DOMAIN_NAME with your email address. Let's Encrypt does not require a valid email but invalid e-mails may be flagged as fake.

:::

Launch the Traefik and Jellyfin services.

```bash
docker compose up -d
```

If you set a PathPrefix (i.e. /jellyfin), you need to configure Jellyfin to expect it. After starting the service, access Jellyfin directly (via the host's IP at port 8096) and change the 'Base URL' in Dashboard / Advanced / Networking to match the '/jellyfin' path (if you used one in this configuration). Afterward, you may wish to create a firewall rule to prevent direct access to Jellyfin at port 8096 on the host, or simply ensure the port is not accessible via the Internet.

Congratulations, your stack with Traefik 2.x and Jellyfin is (hopefully) running! Check the log file or run without the '-d' parameter to review any errors that may come up, particularly with respect to the LetsEncrypt configuration.

---

<!-- source: general/post-install/transcoding/downmix.md -->

# Stereo Downmix

These settings will control how the server downmixes surround sound into stereo when the client only supports stereo sound.

## Stereo Downmix Algorithm

Algorithms used to downmix multi-channel audio to stereo. Each algorithm has its own design goal and has its own strength and weakness. Pick the algorithm that best fit your use case and preference.

### None

Don't use any custom algorithm; instead, use ffmpeg's built-in channel downmixing system. This is the default and safest setting. It guarantees that as long as the input channel layout is supported by ffmpeg, it will always find a way to downmix it to stereo output. A common misconception is that this mode just discards all other channels, which is incorrect. ffmpeg has its own mechanism to build a downmixing matrix and will apply that when possible. When other custom algorithms cannot support the input layout, Jellyfin will fallback to this mode.

**Strengths:**

- Supports all channel layouts that ffmpeg can handle.
- Produces satisfactory mixing results for most use cases.

**Weaknesses:**

- The auto-generated matrix may produce weaker volume levels compared to the original.
- The result might not be well balanced, leading to too low perceived dialog compared to music and sound effects.

### Dave750

A custom mixing algorithm created by [Dave_750 on SuperUser](https://superuser.com/a/1375875). This algorithm divides the center and LFE channels into left and right channels and applies a -3dB gain to the front and back channels to balance the volume. The original algorithm supports only 5.1 inputs, but the Jellyfin implementation extends it to support 7.1 inputs by using AC-4 cascading downmixing.

**Strengths:**

- Maintains the overall volume level effectively.
- Inclusion of the LFE channel can enhance sound effects for some inputs.

**Weaknesses:**

- Due to the low gain coefficient applied to the center channel, dialogues might sound too quiet compared to music.
- Including the LFE channel can have a negative impact because this channel often contains duplicated signals from other channels, which may cause the bass to be overpowering.

### NightmodeDialogue

A custom mixing algorithm created by [Robert Collier on the Doom9 forum](https://forum.doom9.org/showthread.php?t=168267). This algorithm strongly emphasizes the center channel and reduces the volume level for all other channels. The original algorithm supports only 5.1 inputs, but the Jellyfin implementation extends it to support 7.1 inputs by using AC-4 cascading downmixing.

**Strengths:**

- Produces very clear dialogues.
- Music and sound effects are minimized, allowing you to focus on voices.

**Weaknesses:**

- Too quiet sound effects is not ideal for movies.
- Conversations not fully mixed into the center channel will also sound much quieter.

### RFC7845

A standardized downmixing algorithm defined in [RFC7845 Section 5.1.1.5](https://datatracker.ietf.org/doc/html/rfc7845#section-5.1.1.5). This algorithm splits the surround channels between both the left and right stereo channels with gains to maintain perceived intensity, focusing on the front channels. It supports the 3.0, quadraphonic, 5.0, 5.1, 6.1, and 7.1 channel layouts, and includes the LFE channel when available.

**Strengths:**

- Maintains perceived intensity excellently.
- Focus on front channels and inclusion of LFE makes it a good choice for music videos.

**Weaknesses:**

- The original spatial sound is compromised, as all surround channels are equally split into both stereo channels, making the surround sound more like a louder center channel.
- Not ideal for movies due to the loss of spatial mixing and a too-quiet center channel, which can cause sound effects and music to potentially overpower dialogues.

### AC-4

A standardized downmixing algorithm originally created for AC-4 audio, defined in [ETSI TS 103 190-1, Section 6.2.17](https://www.etsi.org/deliver/etsi_ts/103100_103199/10319001/01.03.01_60/ts_10319001v010301p.pdf). Jellyfin's implementation uses the spec-defined default values, applying -3dB gains to both center and surround channels, and -∞dB gain to the LFE channel, effectively discarding it. It supports 3.0, 5.0, 5.1, 7.0, and 7.1 inputs.

**Strengths:**

- A widely adopted industry standard, producing results close to commercial ATSC 3.0 systems.
- Maintains both volume level and auditory spatial attention well.

**Weaknesses:**

- Does not excel as much as other algorithms in their specific strengths.

## Audio boost when downmixing

This option applies a volume gain in normalized ratio when performing a stereo downmix. The valid range is 0.5 to 3. A value of 1 means the original volume level is maintained, while a value of 2 means the volume is increased to 200%. The default value is 2, which is suitable for the default ffmpeg built-in downmixing. If you change the downmix algorithm, remember to adjust this value accordingly, as different algorithms produce different volume levels. Reduce this value to 1 if you're unsure, and increase it if the result is too quiet.

---

<!-- source: general/post-install/transcoding/hardware-acceleration/amd.md -->

# HWA Tutorial On AMD GPU

This tutorial guides you on setting up full video hardware acceleration on AMD integrated GPU and discrete GPU via AMF or VA-API. If you are on macOS, please use [VideoToolbox](./apple.md) instead.

## Acceleration Methods

Hardware accelerated transcoding is supported on AMD GPUs since GCN architecture.

On Windows **AMF** is the only available method.

On Linux there are two methods:

- **VA-API** - Preferred on all GPUs, full acceleration on Polaris(RX400/500)+ GPUs, open source.

- **AMF** - Not recommended, limited support, hardware encoder only, closed source.

The [AMF](https://github.com/GPUOpen-LibrariesAndSDKs/AMF) interface on Windows is based on DXVA/D3D11VA but on Linux it is based on their Pro Vulkan and OpenCL stack, which is a closed source solution. We only provide full hardware acceleration for it on Windows.

The VA-API interface on Linux is an open source implementation. This open driver stack embraces Intel's [Libva](https://github.com/intel/libva) standard and exposes their video hardware via the [Mesa](https://gitlab.freedesktop.org/mesa/mesa) Gallium RadeonSI driver. And thanks to the developers of RADV Vulkan driver, we can interop between the VA-API and Vulkan on Polaris+ GPUs, which make it possible for us to use Vulkan compute to achieve full hardware acceleration on Linux.

:::note

- Unlike NVIDIA NVENC, there is no concurrent encoding sessions limit on AMD GPU.

- AMF and VA-API support headless server on both Windows and Linux, which means a connected monitor is not required.

:::

## Tone-mapping Methods

Hardware accelerated HDR/DV to SDR tone-mapping is supported on **all AMD GPUs that have HEVC 10-bit decoding**.

There are two different methods that can be used on Windows and/or Linux. Pros and cons are listed below:

1. **OpenCL**
   - Pros - Supports Dolby Vision P5, detailed fine-tuning options, widely supported hardware.

   - Cons - Zero-copy is not supported on Linux.

2. **Vulkan**
   - Pros - Supports Dolby Vision P5, libplacebo renderer, ROCm OpenCL runtime is not required.

   - Cons - Linux only, zero-copy only supports Polaris+ GPUs.

## Select GPU Hardware

For beginners, please refer to the [Hardware Selection Guide](/docs/general/administration/hardware-selection) for tips on selecting hardware. For expert users, please continue reading this section.

:::caution

Most AMD dGPUs come with video encoders but be careful with certain models - RX 6400/6500 series don't have video encoders.

:::

AMD Ryzen APU (G/GE/H/HS/HX suffixed models) and Zen 4 based processors have integrated graphics.

Best to check the video codec support via the [AMD product specifications](https://www.amd.com/en/products/graphics/radeon-for-creators/video-editing.html#tabs-b6a36ad588-item-0cb6dbfc4b-tab) before buying a GPU for hardware acceleration.

### Transcode H.264

AVC / H.264 8-bit is still widely used due to its excellent compatibility. All AMD GPUs that support AMF or VA-API can decode and encode it.

- **Decoding & Encoding H.264 8-bit** - Any AMD GPU supporting AMF or VA-API

### Transcode HEVC

HEVC / H.265 remains the first choice for storing 4K 10-bit, HDR and Dolby Vision video. It has mature software encoding support thanks to [x265](https://x265.readthedocs.io/en/master/), as well as the widely implemented hardware encoding support in most GPUs released after 2016.

The HEVC support on AMD is complicated:

- **Decoding HEVC 8-bit** - Radeon R9 Fury and newer (Fiji)

- **Encoding HEVC 8-bit** - Radeon RX 400 series (Polaris) and newer

- **Decoding HEVC 10-bit** - Radeon RX 400 series (Polaris) and newer

- **Encoding HEVC 10-bit** - Ryzen 4000 series APU (Renoir), Radeon RX 5000 series (Navi 1x) and newer

### Transcode AV1

AV1 is a royalty-free, future-proof video codec. It saves a lot of storage space and network bandwidth due to smaller file size. The downside is that decoding and encoding is very demanding on the CPU. Hardware acceleration makes it possible to transcode AV1 streams on the fly. AV1 encoding is supported in Jellyfin 10.9 and newer.

AMD added support for AV1 acceleration in their latest GPUs:

- **Decoding AV1 8/10-bit** - Radeon RX 6000 series (Navi 2x), Ryzen 6000 mobile APU and newer (except RX 6400/6500)

- **Encoding AV1 8/10-bit** - Radeon RX 7000 series (Navi 3x), Ryzen 7000/8000, AI 7/9 HX mobile APU, Ryzen 8000G desktop APU and newer

### Transcode Other Codecs

Please refer to these links:

- [X.org RadeonFeature](https://www.x.org/wiki/RadeonFeature/)

- [GitHub - GPUOpen-LibrariesAndSDKs/AMF](https://github.com/GPUOpen-LibrariesAndSDKs/AMF)

### Speed And Quality

Due to the lack of B-frame support, the encoding quality of the AMD H.264 hardware encoder has been unsatisfactory. Although RX 6000/VCN3.0 brings back the B-frame support, the quality improvement is not great.

The AMD HEVC encoder is far better than the AMD H.264 encoder, and the new AMD AV1 encoding support on RX 7000/VCN4.0 seems to be the savior of AMD encoding quality. Nonetheless they are currently no match for Intel QSV and NVIDIA NVENC. VCN4.0 additionally improved the encoding speed drastically. The encoding quality has been greatly improved in VCN5.0, and it also fixes the issue in VCN4.0 where the AV1 encoder required a height of 64 (1080p wrongly encoded as 1082p with black pixels).

Encoding speed and quality:

- VCN5(RX 9000) >> VCN4(RX 7000) > VCN3/VCN2(RX 6000/RX 5000/Renoir) > VCN1/VCE(Raven/Picasso/GCN GPUs)

## Windows Setups

Windows 10 64-bit and newer is recommended. **AMF is not available in Windows Docker and WSL/WSL2.**

### Known Issues And Limitations On Windows

Please refer to [this section](./known-issues.md#amd-on-windows) for known issues and limitations.

### Configure On Windows Host

1. Wipe the old driver with [DDU](https://www.wagnardsoft.com/) if you upgraded from a pre-GCN AMD GPU without doing a fresh installation.

2. Clean install the latest driver from [AMD Drivers and Support](https://www.amd.com/en/support).

3. Don't allow the GPU to be preempted by the Windows Remote desktop session.
   - Type `gpedit.msc` in Win+R shortcut key dialog and run to open the "Local Group Policy Editor".

   - Navigate in the left tree **[Computer Configuration > Administrative Templates > Windows Components]**

   - Here you can find **[Remote Desktop Services > Remote Desktop Session Host > Remote Session Environment]**

   - On the right side, double click the **[Use hardware graphics adapters for all Remote Desktop Services sessions]**

   - Set **[Disabled]** in the pop-up dialog window and click **[OK]**, reboot the system.

   ![Remote desktop GPU setup](/images/docs/hwa-gpedit-mstsc.png)

4. Enable AMF in Jellyfin and uncheck the unsupported codecs.

### Verify On Windows

1. Play a video in the Jellyfin web client and trigger a video transcoding by setting a lower resolution or bitrate.

2. Open the "Task Manager" and navigate to the GPU page.

3. Check the occupancy of the engines as follows.

   :::note

   Duplicate engine names indicate the GPU may have multiple video engines.

   :::
   - **3D** - 2D/3D engine or GPGPU workload

   - **Copy** - Blitter/Copy engine workload

   - **Video Codec** - Video decoder or encoder workload

   - **Video Decode** - Video decoder workload

   - **Video Encode** - Video encoder workload

   - **Compute** - GPGPU workload

   ![Verify AMD On Windows](/images/docs/hwa-amd-taskmgr.png)

## Linux Setups

A 64-bit Linux distribution is required. **The supported GPU varies by kernel and firmware versions.**

### Known Issues And Limitations On Linux

Please refer to [this section](./known-issues.md#amd-on-linux) for known issues and limitations.

### Configure On Linux Host

#### Debian And Ubuntu Linux

The `jellyfin-ffmpeg*` deb package required by Jellyfin comes with all necessary user mode Mesa drivers.

Besides that you only need to configure the permission of the `jellyfin` user.

:::note

Root permission is required.

:::

1. Assuming you have added the jellyfin repository to your apt source list and installed the `jellyfin-server` and `jellyfin-web`.

2. Install the `jellyfin-ffmpeg8` package. Remove the deprecated `jellyfin` meta package if it breaks the dependencies:

   ```shell
   sudo apt update && sudo apt install -y jellyfin-ffmpeg8
   ```

3. Make sure at least one `renderD*` device exists in `/dev/dri`. Otherwise upgrade your kernel or enable the iGPU in the BIOS.
   Note the permissions and group available to write to it, in this case it is `render` and `video`:

   ```shell
   $ ls -l /dev/dri

   total 0
   drwxr-xr-x  2 root root        120 Mar  5 05:15 by-path
   crw-rw----+ 1 root video  226,   0 Mar  5 05:15 card0
   crw-rw----+ 1 root video  226,   1 Mar  5 05:15 card1
   crw-rw----+ 1 root render 226, 128 Mar  5 05:15 renderD128
   crw-rw----+ 1 root render 226, 129 Mar  5 05:15 renderD129
   ```

4. Add the `jellyfin` user to the `render` and `video` group, then restart the `jellyfin` service:

   :::note

   On some releases, the group may be `input`.

   :::

   ```shell
   sudo usermod -aG render jellyfin
   sudo usermod -aG video jellyfin
   sudo systemctl restart jellyfin
   ```

5. Check the supported VA-API codecs:

   :::note

   `Mesa Gallium driver` indicates that the VA-API interface is supported.

   :::

   ```shell
   sudo /usr/lib/jellyfin-ffmpeg/vainfo --display drm --device /dev/dri/renderD128

   libva info: VA-API version 1.17.0
   libva info: Trying to open /usr/lib/jellyfin-ffmpeg/lib/dri/radeonsi_drv_video.so
   libva info: Found init function __vaDriverInit_1_17
   libva info: va_openDriver() returns 0
   Trying display: drm
   vainfo: VA-API version: 1.17 (libva 2.17.0)
   vainfo: Driver version: Mesa Gallium driver 23.1.0-devel for AMD Radeon RX Vega (vega10, LLVM 15.0.7, DRM 3.49, 6.1.14-1)
   vainfo: Supported profile and entrypoints
   ...
   ```

   `VAEntrypointVLD` means that your card is capable to decode this format, `VAEntrypointEncSlice` means that you can encode to this format.

   | Jellyfin Setting | VA-API Profil                                                                                          |
   | ---------------- | ------------------------------------------------------------------------------------------------------ |
   | H264             | VAProfileH264Baseline<br/>VAProfileH264Main<br/>VAProfileH264High<br/>VAProfileH264ConstrainedBaseline |
   | HEVC             | VAProfileHEVCMain                                                                                      |
   | MPEG2            | VAProfileMPEG2Simple<br/>VAProfileMPEG2Main                                                            |
   | VC1              | VAProfileVC1Simple<br/>VAProfileVC1Main<br/>VAProfileVC1Advanced                                       |
   | VP8              | VAProfileVP8Version0<br/>VAProfileVP8Version1<br/>VAProfileVP8Version2<br/>VAProfileVP8Version3        |
   | VP9              | VAProfileVP9Profile0                                                                                   |
   | AV1              | VAProfileAV1Profile0                                                                                   |
   | HEVC 10bit       | VAProfileHEVCMain10                                                                                    |
   | VP9 10bit        | VAProfileVP9Profile2                                                                                   |

6. Check the Vulkan runtime status:

   ```shell
   sudo /usr/lib/jellyfin-ffmpeg/ffmpeg -v debug -init_hw_device drm=dr:/dev/dri/renderD128 -init_hw_device vulkan@dr

   [AVHWDeviceContext @ 0x557f13a57bc0] GPU listing:
   [AVHWDeviceContext @ 0x557f13a57bc0]     0: AMD Radeon RX Vega (RADV VEGA10) (discrete) (0x687f)
   [AVHWDeviceContext @ 0x557f13a57bc0]     1: llvmpipe (LLVM 15.0.7, 256 bits) (software) (0x0)
   [AVHWDeviceContext @ 0x557f13a57bc0] Device 0 selected: AMD Radeon RX Vega (RADV VEGA10) (discrete) (0x687f)
   [AVHWDeviceContext @ 0x557f13a57bc0] Queue families:
   [AVHWDeviceContext @ 0x557f13a57bc0]     0: graphics compute transfer sparse (queues: 1)
   [AVHWDeviceContext @ 0x557f13a57bc0]     1: compute transfer sparse (queues: 4)
   [AVHWDeviceContext @ 0x557f13a57bc0] Using device extension VK_KHR_push_descriptor
   [AVHWDeviceContext @ 0x557f13a57bc0] Using device extension VK_KHR_sampler_ycbcr_conversion
   [AVHWDeviceContext @ 0x557f13a57bc0] Using device extension VK_KHR_synchronization2
   [AVHWDeviceContext @ 0x557f13a57bc0] Using device extension VK_KHR_external_memory_fd
   [AVHWDeviceContext @ 0x557f13a57bc0] Using device extension VK_EXT_external_memory_dma_buf
   [AVHWDeviceContext @ 0x557f13a57bc0] Using device extension VK_EXT_image_drm_format_modifier
   [AVHWDeviceContext @ 0x557f13a57bc0] Using device extension VK_KHR_external_semaphore_fd
   [AVHWDeviceContext @ 0x557f13a57bc0] Using device extension VK_EXT_external_memory_host
   ...
   ```

7. If you wish to use the second GPU, change `renderD128` to `renderD129` in the Jellyfin dashboard.

8. Enable VA-API in Jellyfin and uncheck the unsupported codecs based on the vainfo output.

#### Linux Mint

Linux Mint uses Ubuntu as its package base.

You can follow the configuration steps of [Debian And Ubuntu Linux](./amd.md#debian-and-ubuntu-linux) but install all Jellyfin packages `jellyfin-server`, `jellyfin-web` and `jellyfin-ffmpeg8` manually from the [Jellyfin Server Releases Page](https://repo.jellyfin.org/releases/server/). Also make sure you choose the correct codename by following the [official version maps](https://linuxmint.com/download_all.php).

#### Arch Linux

:::note

Root permission is required.

:::

1. Install the Archlinux/extra [`jellyfin-ffmpeg`](https://archlinux.org/packages/extra/x86_64/jellyfin-ffmpeg/) package:

   ```shell
   sudo pacman -Syu jellyfin-ffmpeg
   ```

2. User mode Mesa drivers are required to be manually installed for VA-API and RADV Vulkan:
   - [libva-mesa-driver](https://archlinux.org/packages/extra/x86_64/libva-mesa-driver/)

   - [vulkan-radeon](https://archlinux.org/packages/extra/x86_64/vulkan-radeon/)

   ```shell
   sudo pacman -Syu libva-mesa-driver vulkan-radeon
   ```

3. Check the VA-API codecs:

   ```shell
   sudo pacman -Syu libva-utils
   sudo vainfo --display drm --device /dev/dri/renderD128
   ```

4. Check the Vulkan runtime status:

   ```shell
   sudo /usr/lib/jellyfin-ffmpeg/ffmpeg -v debug -init_hw_device drm=dr:/dev/dri/renderD128 -init_hw_device vulkan@dr
   ```

5. Check to the remaining parts of [Debian And Ubuntu Linux](./amd.md#debian-and-ubuntu-linux).

#### Other Distros

We provide **portable** [jellyfin-ffmpeg](https://github.com/jellyfin/jellyfin-ffmpeg) binaries for distros that don't have a regular maintainer.

They can be downloaded from one of these links:

- [Jellyfin repository](https://repo.jellyfin.org/releases/ffmpeg/)

- [Releases · jellyfin/jellyfin-ffmpeg · GitHub](https://github.com/jellyfin/jellyfin-ffmpeg/releases)

:::note

Minimum requirements for glibc and Linux versions:

- x86_64 / amd64 - glibc >= 2.28, Linux >= 4.18 (most distros released in 2018 and later)

:::

Extract and install it to the correct path, change the FFmpeg path in the Jellyfin dashboard to match it:

:::note

Root permission is required.

:::

```shell
cd ~/
mkdir -p jellyfin-ffmpeg
wget https://repo.jellyfin.org/releases/ffmpeg/<VERSION>/jellyfin-ffmpeg_<VERSION>_portable_linux64-gpl.tar.xz
tar -xvf jellyfin-ffmpeg_<VERSION>_portable_linux64-gpl.tar.xz -C jellyfin-ffmpeg
sudo mv jellyfin-ffmpeg /usr/lib
sudo ldd -v /usr/lib/jellyfin-ffmpeg/ffmpeg
```

Install other necessary Mesa driver packages and their dependencies that contain these key words:

- Mesa libva vaapi driver - RadeonSI

- Mesa vulkan driver - RADV

### Configure With Linux Virtualization

#### Official Docker

The official Docker image comes with all necessary user mode Mesa drivers.

What you need to do is pass the host's `render` group id to Docker and modify the configurations to meet your requirements.

:::note

Root permission is required.

:::

1. Query the ids of the `render` and `video` groups on the host system and use it in the Docker CLI or docker-compose file:

   :::note

   On some releases, the group may be `input`.

   :::

   ```shell
   getent group render | cut -d: -f3
   getent group video | cut -d: -f3
   ```

2. Use Docker command line **or** docker compose:
   - Example command line:

     ```shell
     docker run -d \
      --name=jellyfin \
      --volume /path/to/config:/config \
      --volume /path/to/cache:/cache \
      --volume /path/to/media:/media \
      --user 1000:1000 \
      --group-add="122" \ # Change this to match your "render" host group id and remove this comment
      --net=host \
      --restart=unless-stopped \
      --device /dev/dri/renderD128:/dev/dri/renderD128 \
      jellyfin/jellyfin
     ```

   - Example docker-compose configuration file written in YAML:

     ```yaml
     services:
       jellyfin:
         image: jellyfin/jellyfin
         user: 1000:1000
         group_add:
           - '122' # Change this to match your "render" host group id and remove this comment
         network_mode: 'host'
         volumes:
           - /path/to/config:/config
           - /path/to/cache:/cache
           - /path/to/media:/media
         devices:
           - /dev/dri/renderD128:/dev/dri/renderD128
     ```

3. If you wish to use the second GPU on your system, change `renderD128` to `renderD129`.

4. For trying out the unstable build, change `jellyfin/jellyfin` to `jellyfin/jellyfin:unstable` on your own risk.

5. Check the VA-API codecs:

   ```shell
   docker exec -it jellyfin /usr/lib/jellyfin-ffmpeg/vainfo --display drm --device /dev/dri/renderD128
   ```

6. Check the Vulkan runtime status:

   ```shell
   docker exec -it jellyfin /usr/lib/jellyfin-ffmpeg/ffmpeg -v debug -init_hw_device vulkan
   ```

7. Enable VA-API in Jellyfin and uncheck the unsupported codecs.

#### Linuxserver.io Docker

LSIO Docker images are maintained by [linuxserver.io](https://www.linuxserver.io/), please refer their docs from [GitHub - linuxserver/docker-jellyfin](https://github.com/linuxserver/docker-jellyfin).

:::note

The paths of Jellyfin config and data folders in the official and LSIO Docker images are different. So they cannot be easily exchanged.

:::

#### Other Virtualizations

Other Virtualizations are not verified and may or may not work on AMD GPU.

Refer to the [HWA Tutorial On Intel GPU - Configure With Linux Virtualization](./intel.md#configure-with-linux-virtualization) for more information.

### Verify On Linux

There is no reliable way to read the occupancy of the VCE/UVD/VCN engines on AMD GPU on Linux.

But you can still verify this by reading other engines with the `radeontop` tool.

:::note

Root permission is required.

:::

1. Install the `radeontop` package. The name varies between distros.
   - On Debian & Ubuntu:

     ```shell
     sudo apt update && sudo apt install -y radeontop
     ```

   - On Arch Linux:

     ```shell
     sudo pacman -Syu radeontop
     ```

2. Play a video in the Jellyfin web client and trigger a video transcoding by setting a lower resolution or bitrate.

3. Use `radeontop` command to check the occupancy of 3D engines.

---

<!-- source: general/post-install/transcoding/hardware-acceleration/apple.md -->

# HWA Tutorial On Mac

This tutorial guides you on setting up full video hardware acceleration on Apple Macs via VideoToolbox.

## Acceleration Methods

[VideoToolbox](https://developer.apple.com/documentation/videotoolbox) is the only available method on macOS. Please look at our guides for [Intel](./intel.md) or [AMD](./amd.md) if you have installed Windows or Linux on your Intel Mac.

To achieve full acceleration, [Metal](https://developer.apple.com/metal/) is required.

## Tone-mapping Methods

Hardware accelerated HDR to SDR tone-mapping is supported on all Macs from 2017 and later, with the exception of the MacBook Air (13-inch, 2017).

There are two different methods that can be used. Pros and cons are listed below:

1. **Metal**

   - Pros: Supports Dolby Vision P5, detailed fine-tuning options.

   - Cons: Slower on low end GPUs, especially on Intel iGPUs.

2. **VideoToolbox Native**

   - Pros: Lower power consumption, less dependency on GPU performance, good visual quality without manual fine-tuning.

   - Cons: Lack of tuning options, does not support Dolby Vision P5.

When both methods are enabled, VideoToolbox Native will be used for most videos, and Metal will only be used as a fallback for Dolby Vision Profile 5 videos.

## Select System Hardware

Hardware accelerated transcoding is supported on all Macs that support [VideoToolbox](https://developer.apple.com/documentation/videotoolbox). This includes most 2011 and later Macs.<sup>\*</sup>

Full acceleration is available on most Macs from 2017 and later, with the exception of the MacBook Air (13-inch, 2017).

To have native Apple Silicon support, Jellyfin server 10.9.0+ and `jellyfin-ffmpeg6` 6.0.1-5 or higher is required.

While hardware acceleration via VideoToolbox might work on older series Macs, it is not officially supported.

If your Mac does not have an internal display, you may need to connect it to a monitor or use a dummy plug to prevent the GPU from being throttled.

<sup>\*</sup> VideoToolbox may fallback to software decoding/encoding or stop working when the task exceeds its hardware capability. The older your Mac, the more this will occur. Macs from 2017 and later, especially Apple Silicon Macs are strongly recommended.

### Transcode H.264

AVC / H.264 8-bit is still widely used due to its excellent compatibility. Most GPUs after 2011 can decode and encode it.

Any VideoToolbox-supported Mac supports decoding and encoding H.264 8-bit.

### Transcode HEVC

HEVC / H.265 remains the first choice for storing 4K 10-bit, HDR and Dolby Vision video. It has mature software encoding support thanks to [x265](https://x265.readthedocs.io/en/master/), as well as the widely implemented hardware encoding support in most GPUs released after 2016.

Macs from 2017 and later, excluding the MacBook Air (13-inch, 2017), support decoding and encoding HEVC.

### Transcode AV1

Starting with the M3 series, Apple Silicon-based Mac supports hardware-accelerated decoding of AV1 video.

### Performance Consideration

An Apple Silicon-based Mac is preferred in most cases. Even an entry-level M1 can handle three 4K 24fps Dolby Vision HEVC 10-bit transcoding tasks simultaneously while performing tone-mapping to SDR.<sup>1</sup> <sup>2</sup>

The "Max" variant chips come with an additional video encoding engine. VideoToolbox can utilize this extra engine even when there is only a single transcoding session, enabling support for 4K 120fps transcoding and tone-mapping.<sup>1</sup>

The "Ultra" variant chips feature 2 video decoding engines and 4 video encoding engines, effectively doubling the capability compared to the "Max" variant chips.

On legacy Intel Macs, you may encounter performance issues with tone-mapping using Metal on 4K videos if your Mac doesn't have an AMD GPU. However, it is still adequate for transcoding SDR videos.

<sup>1</sup> Using prefer speed encoder preset.

<sup>2</sup> The simultaneous session count is a soft limit. You can run more sessions if you want, but the transcoding performance of each session may be reduced to a point where video playback starts to stutter.

## macOS Setups

**macOS 12 and later** are officially supported. Older versions might work, but are not supported.

### Configure

- Enable VideoToolbox in the Jellyfin Dashboard under the Playback section and deselect unsupported codecs for your Mac.
- Check `Enable VideoToolbox Tone mapping` if you want to use VideoToolbox native tone-mapping.
- Check `Enable Tone mapping` if you want to use Metal-based tone-mapping.
- Optionally, select an `Encoding Preset`. The `veryslow`, `slower`, `slow`, and `medium` presets prioritize quality, while `fast`, `faster`, `veryfast`, `superfast`, and `ultrafast` prioritize speed. The default `Auto` setting prioritizes speed.

### Verify

1. Play a video in the Jellyfin web client and trigger video transcoding by setting a lower resolution or bitrate.

2. Open the "Activity Monitor" and search for ffmpeg.

3. If ffmpeg is not using a few hundred percent CPU, then hardware acceleration is working. It is normal to see the GPU usage close to 0. For pure transcoding, everything is performed on a dedicated accelerator, and that will not count as GPU usage under macOS.

---

<!-- source: general/post-install/transcoding/hardware-acceleration/index.md -->

# Hardware Acceleration

The Jellyfin server can offload on the fly video transcoding by utilizing an integrated or discrete graphics card ([GPU](https://en.wikipedia.org/wiki/Graphics_processing_unit)) suitable to accelerate this workloads very efficiently without straining your CPU.

## Supported Acceleration Methods

The Jellyfin server uses a modified version of [FFmpeg](http://ffmpeg.org/) as its transcoder, namely [jellyfin-ffmpeg](https://github.com/jellyfin/jellyfin-ffmpeg). It enables the Jellyfin server to access the fixed-function video codecs, video processors and [GPGPU](https://en.wikipedia.org/wiki/General-purpose_computing_on_graphics_processing_units) computing interfaces provided by vendor of the installed GPU and the operating system.

The supported and validated video [hardware acceleration (HWA)](https://trac.ffmpeg.org/wiki/HWAccelIntro) methods are:

- **Intel** Quick Sync Video (QSV)

- **NVIDIA** NVDEC/NVENC (NVENC)

- **AMD** Advanced Media Framework (AMF)

- **Intel/AMD** Video Acceleration API (VA-API, Linux only)

- **Apple** Video Toolbox (macOS only)

- **Rockchip** RKMPP (Linux only)

## Full & Partial Acceleration

The transcoding pipeline usually has multiple stages, which can be simplified to:

- Video Decoding

- Video Deinterlacing (optional)

- Video Scaling & Format conversion (optional)

- Video HDR/DV Tone-mapping (optional)

- Video Subtitle burn-in (optional)

- Video Encoding

- Zero-copy in above stages

:::note

Some of these stages cannot be GPU accelerated due to software, hardware or driver limitations.

Partial acceleration may result in higher CPU usage and lower transcoding speed.

:::

Jellyfin supports full acceleration for:

- Mainstream Intel and Nvidia GPUs on Windows and Linux
- AMD Polaris and newer GPUs on Linux via VA-API and Vulkan interop
- Older AMD GPUs on Windows
- Rockchip VPU of RK3588/3588S
- Intel and Apple Silicon on macOS 12 and above

Using [jellyfin-ffmpeg](https://github.com/jellyfin/jellyfin-ffmpeg/releases) with Jellyfin is highly recommended, which has a `-Jellyfin` suffix in the version string.

```shell
$ /usr/lib/jellyfin-ffmpeg/ffmpeg

ffmpeg version 6.0.1-Jellyfin Copyright (c) 2000-2023 the FFmpeg developers
  built with gcc 12.2.0 (crosstool-NG 1.25.0.90_cf9beb1)
...
```

:::caution

Using FFmpeg binaries downloaded from somewhere else will result in partial acceleration.

Jellyfin-ffmpeg usually ships with our deb package, official Docker images and Windows installers.

The only exception is when using a portable installation or an unsupported distro, then it's required to manually download and set it in Jellyfin.

:::

## Configure & Verify Hardware Acceleration

There are some preparations that need to be done before enabling hardware acceleration.

The specific configuration steps may vary between GPU vendors, installation methods, and operating systems.

On Linux you can check available GPU using the `lspci` command:

```shell
lspci -nn | grep -Ei "3d|display|vga"
```

Or using `lshw`:

```shell
lshw -C display
```

See the table below to pick the best hardware acceleration method for your hardware:

| GPU Vendor | Windows                                       | macOS                      | Linux                                     |
| ---------- | --------------------------------------------- | -------------------------- | ----------------------------------------- |
| AMD        | [AMF (Windows)](./amd.md#windows-setups)      | [VideoToolbox](./apple.md) | [VAAPI (AMD)](./amd.md#linux-setups)      |
| Apple      | N/A                                           | [VideoToolbox](./apple.md) | N/A                                       |
| Intel      | [QSV (Windows)](./intel.md#windows-setups)    | [VideoToolbox](./apple.md) | [QSV (Linux)](./intel.md#linux-setups)    |
| Nvidia     | [NVENC (Windows)](./nvidia.md#windows-setups) | N/A                        | [NVENC (Linux)](./nvidia.md#linux-setups) |
| Rockchip   | N/A                                           | N/A                        | [RKMPP](./rockchip.md)                    |

## Remote Hardware Acceleration

If your Jellyfin server does not support hardware acceleration, but you have another machine that does, you can leverage [rffmpeg](https://github.com/joshuaboniface/rffmpeg) to delegate the transcoding to another machine.

:::note

Currently Linux-only and requires SSH between the machines, as well as shared storage for media and the Jellyfin data directory.

:::

## Hardware Accelerated Tone-mapping

Jellyfin supports hardware accelerated tone-mapping of HDR10 and HLG to SDR.

Dolby Vision (P5 & P8) to SDR tone-mapping is supported in Jellyfin 10.8 and requires jellyfin-ffmpeg 5.0.1-5 or newer.

:::note

- Intel VPP HDR10 tone-mapping is supported on Intel QSV and VA-API on Linux.

- VPP is preferred if both tone-mapping options are enabled.

- Rockchip RKMPP does support Dolby Vision tone-mapping Jellyfin 10.11 and later versions.

:::

## Tips For Hardware Acceleration

- Avoid H.264 / AVC 10-bit videos

  :::tip

  The hardware decoding of H.264 / AVC 10-bit (High 10 profile) video is not supported by any Intel, NVIDIA and AMD GPU.
  It is only supported by Apple Silicon and Rockchip. Jellyfin will fall back to software decoding for it when there is
  no hardware decoder available. Consider upgrading such video to H.265 / HEVC 10-bit (Main 10 profile).

  :::

- iGPU / APU Prefer dual-channel memory

  :::tip

  Integrated GPUs take up a portion of system memory as their video memory, which means using dual-channel memory can double the video memory bandwidth. This can be useful while computing intensive workloads such as hardware HDR/DV tone-mapping.

  :::

- Use SSD or RamDisk for caching

  :::tip

  On modern GPUs the peak throughput of video transcoding can be limited by the I/O speed of your hard drives. In this case, an SSD or RamDisk can be used for caching the transcoded temporary video segments.

  :::

- Tune encoder presets to trade off quality for speed

  :::tip

  Hardware encoder presets can greatly affect encoding speed. You can lower this preset in the Jellyfin dashboard to sacrifice encoding quality to maximize speed, or raise the preset to optimize encoding quality on an overkill GPU.

  :::

## Raspberry Pi Hardware Acceleration Support Deprecation

Jellyfin previously supported hardware acceleration on Raspberry Pi via `OpenMAX OMX` in Jellyfin 10.8, with partial support for Raspberry Pi via `V4L2` in 10.9. However, the support never reached the level of maturity seen with other acceleration methods. Many operations fell back to the already underperforming CPU, due to the lacking of full hardware acceleration. The situation worsened with the release of the latest generation of Raspberry Pi 5, which lacks hardware encoders entirely, rendering further development of hardware acceleration on this platform impractical.

As a result, we have to deprecate `V4L2` support for Raspberry Pi, unfortunately. While it may continue to work for now, future updates to the Linux kernel or FFmpeg could break this support, and it's unlikely that we'll address any resulting issues. This decision may be reversed if future Raspberry Pi models reintroduce hardware encoders.

---

<!-- source: general/post-install/transcoding/hardware-acceleration/intel.md -->

# HWA Tutorial On Intel GPU

This tutorial guides you on setting up full video hardware acceleration on Intel integrated GPUs and ARC discrete GPUs via QSV and VA-API. If you are on macOS, please use [VideoToolbox](./apple.md) instead.

## Acceleration Methods

Hardware accelerated transcoding is supported on most Intel GPUs.

On Windows **QSV** is the only available method.

On Linux there are two methods:

- **QSV** - **Preferred on mainstream GPUs**, for better performance

- **VA-API** - Required by pre-Broadwell legacy GPUs, for compatibility

:::note

Linux VA-API supports nearly all Intel GPUs.

Linux QSV [supported platforms](https://github.com/intel/media-driver#supported-platforms) are limited to Broadwell (5th gen Core) and newer.

:::

The QSV interface provided by Intel [OneVPL](https://github.com/intel/vpl-gpu-rt) / [MediaSDK](https://github.com/Intel-Media-SDK/MediaSDK) is a high-level implementation based on Linux VA-API and Windows DXVA/D3D11VA providing better performance and more fine-tuning options on supported platforms.

QSV can be used together with VA-API and DXVA/D3D11VA for a more flexible hybrid transcoding pipeline.

:::caution

**ICL** (Ice Lake) / **JSL** (Jasper Lake) / **EHL** (Elkhart Lake) and older generations are losing support for QSV on Linux, since the MediaSDK runtime has been deprecated by Intel, and may stop working in a few years, by which point you will have to switch to VA-API. Please use newer hardware if you are shopping for hardware.

Please read [deprecation notice](https://github.com/Intel-Media-SDK/MediaSDK) and [legacy platforms support](https://github.com/intel/compute-runtime/blob/master/LEGACY_PLATFORMS.md) for more info.

:::

:::note

- Unlike NVIDIA NVENC, there is no concurrent encoding sessions limit on Intel iGPU and ARC dGPU.

- QSV and VA-API support headless server on both Windows and Linux, which means a connected monitor is not required.

:::

## Tone-mapping Methods

Hardware accelerated HDR/DV to SDR tone-mapping is supported on **all Intel GPUs that have HEVC 10-bit decoding**.

There are two different methods that can be used on Windows and/or Linux. Pros and cons are listed below:

1. **OpenCL**
   - Pros - Supports Dolby Vision P5, detailed fine-tuning options, widely supported hardware.

   - Cons - The OpenCL runtime sometimes need to be manually installed on Linux.

2. **QSV VPP**
   - Pros - Lower power consumption, realized by Intel fixed-function LUT hardware.

   - Cons - Poor tuning options, limited supported GPU models, **currently only available on Linux**.

:::note

The `Prefer OS native DXVA or VA-API hardware decoders` feature toggles between the native decoders and the QSV decoders. Dolby Vision support requires that this option be checked.

:::

## Select GPU Hardware

For beginners, please refer to the [Hardware Selection Guide](/docs/general/administration/hardware-selection) for tips on selecting hardware. For expert users, please continue reading this section.

:::caution

Do not use models of Intel processors ending with "F" - those do not have an integrated GPU.

:::

Quick Sync Video support can be checked via the [Intel ark website](https://ark.intel.com/content/www/us/en/ark.html) prior to buying a new GPU suitable for hardware acceleration.

### Transcode H.264

AVC / H.264 8-bit is still widely used due to its excellent compatibility. All Intel GPUs that support QSV can decode and encode it.

- **Decoding & Encoding H.264 8-bit** - Any Intel GPU that supports Quick Sync Video (QSV)

### Transcode HEVC

HEVC / H.265 remains the first choice for storing 4K 10-bit, HDR and Dolby Vision video. It has mature software encoding support thanks to [x265](https://x265.readthedocs.io/en/master/), as well as the widely implemented hardware encoding support in most GPUs released after 2016.

Intel GPUs are no exception:

- **Decoding & Encoding HEVC 8-bit** - Gen 9 Skylake (6th Gen Core) and newer

- **Decoding & Encoding HEVC 10-bit** - Gen 9.5 Kaby Lake (7th Gen Core), Apollo Lake, Gemini Lake (Pentium and Celeron) and newer

:::note

Note that the 6th Gen Core with HD 5xx iGPUs lacks 10-bit support, it's best to choose 7th Gen and newer processors, which usually have HD / UHD 6xx series iGPUs.

:::

### Transcode AV1

AV1 is a royalty-free, future-proof video codec. It saves a lot of storage space and network bandwidth due to smaller file size. The downside is that decoding and encoding is very demanding on the CPU. Hardware acceleration makes it possible to transcode AV1 streams on the fly. AV1 encoding is supported in Jellyfin 10.9 and newer.

Intel added support for AV1 acceleration in their latest GPUs:

- **Decoding AV1 8/10-bit** - Gen 12 Tiger Lake (11th Gen Core) and newer

- **Encoding AV1 8/10-bit** - Gen 12.5 DG2 / ARC A-series, Gen 12.7 Meteor Lake (14th Gen Core Mobile / 1st Gen Core Ultra) and newer

:::note

Note that Jasper Lake and Elkhart Lake processors are 10th Gen Pentium/Celeron/Atom, which don't have AV1 acceleration.

:::

### Transcode Other Codecs

Please refer to these links:

- [Intel Media Capabilities documentation](https://www.intel.com/content/www/us/en/docs/onevpl/developer-reference-media-intel-hardware/1-1/overview.html)

- [Linux media-driver/iHD capabilities](https://github.com/intel/media-driver#decodingencoding-features)

- [Linux vaapi-driver/i965 capabilities](https://github.com/intel/intel-vaapi-driver/blob/master/README)

### Speed And Quality

Intel improves the speed and video quality of its fixed-function encoders between each generation of graphics architectures.

They can be divided into 4 tiers by their performance：

- **Entry-Level** - HD / UHD 600, 605 and 61x

  :::tip

  These iGPUs usually come from mini PC boxes or NASes and they can transcode HEVC 10-bit and apply tone-mapping filters. You can't expect much due to performance and power constraints, but it's still adequate for personal use.

  :::

- **Mainstream** - HD / UHD 620, 630, Iris 640, 655 and the Gen 11 graphics

  :::tip

  These iGPUs have more computing power than entry-level, which makes them capable of multiple 4k HDR HEVC 10-bit transcoding at the same time. Note that the Gen 11 graphics have a slightly improved encoder quality over Gen 9.

  :::

- **High-Performance** - UHD 7xx series and Iris Xe graphics

  :::tip

  These GPUs use Gen 12 XeLP architecture with AV1 hardware decoding, [significantly improved video quality and speed](https://github.com/intel/media-delivery/blob/master/doc/benchmarks/intel-iris-xe-max-graphics/intel-iris-xe-max-graphics.md). Models like the UHD 770 and Iris Xe feature a second MFX video engine, which enhances its concurrent transcoding capabilities.

  :::

- **Hardcore** - ARC A & B-series discrete and integrated GPU

  :::tip

  ARC A-series GPUs use Gen 12.5 XeHPG architecture, which continues to improve on the basis of XeLP, supports [AV1 hardware encoding and improved H.264 and HEVC encoding](https://github.com/intel/media-delivery/blob/master/doc/benchmarks/intel-data-center-gpu-flex-series/intel-data-center-gpu-flex-series.rst). This makes it competitive with the medium preset of the x264 and x265 software encoders. All ARC A-series GPU models come with two MFX video engines. The encoding quality on the ARC B-series is similar to its predecessor, but with slightly improved encoding speeds.

  :::

### OneVPL And MediaSDK

[OneVPL](https://github.com/intel/vpl-gpu-rt) is a new QSV implementation to supersede [MediaSDK](https://github.com/Intel-Media-SDK/MediaSDK). Both provide the Quick Sync Video (QSV) runtime.

Intel supports OneVPL on Gen 12+ graphics (11th Gen Core and newer processor, namely Tiger Lake & Rocket Lake).

:::note

- The most notable difference is that OneVPL supports the new AV1 hardware encoder on ARC GPU.

- [FFmpeg 6.0](http://ffmpeg.org/download.html#release_6.0) enables OneVPL. This process is seamless for the end users.

:::

### ARC GPU Support

Jellyfin server support Intel ARC **Alchemist/A-series** discrete GPU on both Windows and Linux **6.2+**. For using ARC **Battlemage/B-series** discrete GPU on Linux, kernel version **6.12+** is required. Windows is also supported, just install the GPU driver.

You only need to follow the [Windows Setups](./intel.md#windows-setups) and [Linux Setups](./intel.md#linux-setups) to configure and verify it.

:::tip

- [Resizable-BAR](https://www.intel.com/content/www/us/en/support/articles/000090831/graphics.html) is only mandatory for hardware acceleration on ARC **B-series** cards, or the media driver will crash the transcoder. For ARC **A-series** cards, the media driver can tolerate not having it enabled but it's also recommended to enable Resizable-BAR if the processor, motherboard and BIOS support it, to achieve the best performance.

- [ASPM](https://www.intel.com/content/www/us/en/support/articles/000092564/graphics.html) should be enabled in the BIOS if supported. This greatly reduces the idle power consumption of the ARC GPU.

- Low-Power encoding is used by default on ARC GPUs. **GuC & HuC firmware can be missing on older distros**, you might need to manually download it from the [Kernel firmware git](https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git/tree/i915).

- Old kernel build configs [may not have the MEI modules enabled](https://gitlab.freedesktop.org/drm/intel/-/issues/7732), which are necessary for using ARC GPU on Linux.

- Starting from ARC **Battlemage/B-series** discrete GPUs, Intel has enabled the **xe** kernel driver by default on new GPUs (Xe-2 and newer architectures) to replace the long-standing **i915** kernel driver. Low-power encoding, GuC and HuC firmware are automatically enabled, and users should not refer to settings like `i915.enable_guc=xxx`, which are no longer relevant.

:::

## Windows Setups

Windows 10 64-bit and newer is recommended. **QSV is not available on Windows Docker and WSL/WSL2.**

### Known Issues And Limitations On Windows

Please refer to [this section](/docs/general/post-install/transcoding/hardware-acceleration/known-issues#intel-on-windows) for known issues and limitations

### Configure On Windows Host

1. Wipe the old driver with [DDU](https://www.wagnardsoft.com/) if you upgraded from a pre-6th Gen Intel processor without doing a fresh installation.

2. Clean install the latest EXE or INF driver from [Intel download center](https://www.intel.com/content/www/us/en/download-center/home.html).

3. Don't allow the GPU to be preempted by the Windows Remote desktop session.
   - Type `gpedit.msc` in Win+R shortcut key dialog and run to open the "Local Group Policy Editor".

   - Navigate in the left tree **[Computer Configuration > Administrative Templates > Windows Components]**

   - Here you can find **[Remote Desktop Services > Remote Desktop Session Host > Remote Session Environment]**

   - On the right side, double click the **[Use hardware graphics adapters for all Remote Desktop Services sessions]**

   - Set **[Disabled]** in the pop-up dialog window and click **[OK]**, reboot the system.

   ![Remote desktop GPU setup](/images/docs/hwa-gpedit-mstsc.png)

4. Enable QSV in Jellyfin and uncheck the unsupported codecs.

### Verify On Windows

1. Play a video in the Jellyfin web client and trigger a video transcoding by setting a lower resolution or bitrate.

2. Open the "Task Manager" and navigate to the GPU page.

3. Check the occupancy of the engines as follows.

   :::note

   Duplicate engine names indicate the GPU may have multiple MFX video engines.

   :::
   - **3D** - 2D/3D engine, QSV VPP or GPGPU workload

   - **Copy** - Blitter/Copy engine workload

   - **Video Decode** - QSV decoder or encoder workload

   - **Video Processing** - QSV VPP processor workload

   - **Compute** - GPGPU or QSV VPP workload (only available on ARC / DG2+)

   ![Verify Intel On Windows](/images/docs/hwa-intel-taskmgr.png)

## Linux Setups

A 64-bit Linux distribution is required. **The supported GPU varies by kernel and firmware versions.**

### Known Issues And Limitations On Linux

Please refer to [this section](/docs/general/post-install/transcoding/hardware-acceleration/known-issues#intel-on-linux) for known issues and limitations

### Configure On Linux Host

#### Debian And Ubuntu Linux

The `jellyfin-ffmpeg*` deb package comes with all necessary user mode Intel media drivers except OpenCL (see below).

:::note

Root permission is required.

:::

1. Assuming you have added the jellyfin repository to your apt source list and installed the `jellyfin-server` and `jellyfin-web`, if you choose to use vanilla ffmpeg, instead of jellyfin-ffmpeg, you will need to install the following [intel packages](https://github.com/intel/media-driver/wiki).

   :::note
   If you are running Debian, you will need to add "non-free" to your apt config.
   :::

2. Install the `jellyfin-ffmpeg8` package. Remove the deprecated `jellyfin` meta package if it breaks the dependencies:

   ```shell
   sudo apt update && sudo apt install -y jellyfin-ffmpeg8
   ```

3. Make sure at least one `renderD*` device exists in `/dev/dri`. Otherwise upgrade your kernel or enable the iGPU in the BIOS.

   :::note

   Note the permissions and group available to write to it, in this case it is `render`:

   :::

   ```shell
   $ ls -l /dev/dri

   total 0
   drwxr-xr-x  2 root root        120 Mar  5 05:15 by-path
   crw-rw----+ 1 root video  226,   0 Mar  5 05:15 card0
   crw-rw----+ 1 root video  226,   1 Mar  5 05:15 card1
   crw-rw----+ 1 root render 226, 128 Mar  5 05:15 renderD128
   crw-rw----+ 1 root render 226, 129 Mar  5 05:15 renderD129
   ```

4. Add the `jellyfin` user to the `render` group, then restart `jellyfin` service:

   :::note

   On some releases, the group may be `video` or `input` instead of `render`.

   :::

   ```shell
   sudo usermod -aG render jellyfin
   sudo systemctl restart jellyfin
   ```

5. Check the version of `intel-opencl-icd` thats the Linux distro provides:

   :::note

   This package may not be available for newer distros since it [currently relies on LLVM 14](https://github.com/intel/intel-graphics-compiler/issues/289), which may not available in releases like Debian Trixie. If this is the case a release from the [Intel compute-runtime repository](https://github.com/intel/compute-runtime/releases) may be used instead.

   :::

   ```shell
   $ apt policy intel-opencl-icd

   intel-opencl-icd:
     Installed: (none)
     Candidate: 22.14.22890-1
   ...
   ```

6. If the version is newer than `22.xx.xxxxx` just install it. For the latest products like N95/N100 and Arc A380, support is provided in `23.xx.xxxxx` and newer. Otherwise install from [Intel compute-runtime repository](https://github.com/intel/compute-runtime/releases).

   ```shell
   sudo apt install -y intel-opencl-icd
   ```

7. Check the supported QSV / VA-API codecs:

   :::note
   - `iHD driver` indicates support for the QSV and VA-API interfaces.

   - `i965 driver` indicates only support for the VA-API interface, which should only be used on pre-Broadwell platforms.

   :::

   ```shell
   sudo /usr/lib/jellyfin-ffmpeg/vainfo --display drm --device /dev/dri/renderD128

   libva info: VA-API version 1.17.0
   libva info: Trying to open /usr/lib/jellyfin-ffmpeg/lib/dri/iHD_drv_video.so
   libva info: Found init function __vaDriverInit_1_17
   libva info: va_openDriver() returns 0
   Trying display: drm
   vainfo: VA-API version: 1.17 (libva 2.17.0)
   vainfo: Driver version: Intel iHD driver for Intel(R) Gen Graphics - 23.1.2 (xxxxxxx)
   vainfo: Supported profile and entrypoints
   ...
   ```

8. Check the OpenCL runtime status:

   ```shell
   sudo /usr/lib/jellyfin-ffmpeg/ffmpeg -v verbose -init_hw_device vaapi=va:/dev/dri/renderD128 -init_hw_device opencl@va

   [AVHWDeviceContext @ 0x55cc8ac21a80] 0.0: Intel(R) OpenCL HD Graphics / Intel(R) Iris(R) Xe Graphics [0x9a49]
   [AVHWDeviceContext @ 0x55cc8ac21a80] Intel QSV to OpenCL mapping function found (clCreateFromVA_APIMediaSurfaceINTEL).
   [AVHWDeviceContext @ 0x55cc8ac21a80] Intel QSV in OpenCL acquire function found (clEnqueueAcquireVA_APIMediaSurfacesINTEL).
   [AVHWDeviceContext @ 0x55cc8ac21a80] Intel QSV in OpenCL release function found (clEnqueueReleaseVA_APIMediaSurfacesINTEL).
   ...
   ```

9. If you wish to use the second GPU, change `renderD128` to `renderD129` in the Jellyfin dashboard.

10. Enable QSV or VA-API in Jellyfin and uncheck the unsupported codecs.

#### Linux Mint

Linux Mint uses Ubuntu as its package base.

You can follow the configuration steps of [Debian And Ubuntu Linux](./intel.md#debian-and-ubuntu-linux) but install all Jellyfin packages `jellyfin-server`, `jellyfin-web` and `jellyfin-ffmpeg8` manually from the [Jellyfin Server Releases Page](https://repo.jellyfin.org/releases/server/). Also make sure you choose the correct codename by following the [official version maps](https://linuxmint.com/download_all.php).

#### Arch Linux

:::note

Root permission is required.

:::

1. Install the Archlinux/extra [`jellyfin-ffmpeg`](https://archlinux.org/packages/extra/x86_64/jellyfin-ffmpeg/) package:

   ```shell
   sudo pacman -Syu jellyfin-ffmpeg
   ```

2. User mode Intel media drivers and the OpenCL runtime are required to be manually installed for enabling QSV / VA-API:
   - [intel-media-driver](https://archlinux.org/packages/extra/x86_64/intel-media-driver/)

   - [intel-media-sdk](https://archlinux.org/packages/extra/x86_64/intel-media-sdk/)

   - [onevpl-intel-gpu](https://archlinux.org/packages/extra/x86_64/onevpl-intel-gpu/)

   - [intel-compute-runtime](https://archlinux.org/packages/extra/x86_64/intel-compute-runtime/)

   - [libva-intel-driver](https://archlinux.org/packages/extra/x86_64/libva-intel-driver/)

3. Check the QSV / VA-API codecs and the OpenCL runtime status:

   ```shell
   sudo pacman -Syu libva-utils
   sudo vainfo --display drm --device /dev/dri/renderD128
   sudo /usr/lib/jellyfin-ffmpeg/ffmpeg -v verbose -init_hw_device vaapi=va:/dev/dri/renderD128 -init_hw_device opencl@va
   ```

4. Check to the remaining parts of [Debian And Ubuntu Linux](./intel.md#debian-and-ubuntu-linux).

#### Other Distros

We provide **portable** [jellyfin-ffmpeg](https://github.com/jellyfin/jellyfin-ffmpeg) binaries for distros that don't have a regular maintainer.

They can be downloaded from one of these links:

- [Jellyfin repository](https://repo.jellyfin.org/releases/ffmpeg/)

- [Releases · jellyfin/jellyfin-ffmpeg · GitHub](https://github.com/jellyfin/jellyfin-ffmpeg/releases)

:::note

Minimum requirements for glibc and Linux versions:

- x86_64 / amd64 - glibc >= 2.28, Linux >= 4.18 (most distros released in 2018 and later)

:::

Extract and install it to the correct path, change the FFmpeg path in the Jellyfin dashboard to match it:

:::note

Root permission is required.

:::

```shell
cd ~/
mkdir -p jellyfin-ffmpeg
wget https://repo.jellyfin.org/releases/ffmpeg/<VERSION>/jellyfin-ffmpeg_<VERSION>_portable_linux64-gpl.tar.xz
tar -xvf jellyfin-ffmpeg_<VERSION>_portable_linux64-gpl.tar.xz -C jellyfin-ffmpeg
sudo mv jellyfin-ffmpeg /usr/lib
sudo ldd -v /usr/lib/jellyfin-ffmpeg/ffmpeg
```

Install other necessary Intel driver packages and their dependencies that contain these key words:

- Intel media driver - iHD

- Intel vaapi driver - i965

- Intel media sdk - MFX

- Intel oneVPL-intel-gpu - VPL

- Intel compute runtime - OpenCL

### Configure With Linux Virtualization

#### Official Docker

The official Docker image comes with all necessary user mode Intel media drivers and the OpenCL runtime.

What you need to do is pass the host's `render` group id to Docker and modify the configurations to meet your requirements.

1. Query the id of the `render` group on the host system and use it in the Docker CLI or docker-compose file:

   :::note

   On some releases, the group may be `video` or `input` instead of `render`.

   :::

   ```shell
   getent group render | cut -d: -f3
   ```

2. Use docker command line **or** docker compose:
   - Example command line:

     ```shell
     docker run -d \
      --name=jellyfin \
      --volume /path/to/config:/config \
      --volume /path/to/cache:/cache \
      --volume /path/to/media:/media \
      --user 1000:1000 \
      --group-add="122" \ # Change this to match your "render" host group id and remove this comment
      --net=host \
      --restart=unless-stopped \
      --device /dev/dri/renderD128:/dev/dri/renderD128 \
      jellyfin/jellyfin
     ```

   - Example docker-compose configuration file written in YAML:

     ```yaml
     services:
       jellyfin:
         image: jellyfin/jellyfin
         user: 1000:1000
         group_add:
           - '122' # Change this to match your "render" host group id and remove this comment
         network_mode: 'host'
         volumes:
           - /path/to/config:/config
           - /path/to/cache:/cache
           - /path/to/media:/media
         devices:
           - /dev/dri/renderD128:/dev/dri/renderD128
     ```

3. If you wish to use the second GPU on your system, change `renderD128` to `renderD129`.

4. For trying out the unstable build, change `jellyfin/jellyfin` to `jellyfin/jellyfin:unstable` on your own risk.

5. Check the QSV and VA-API codecs:

   ```shell
   docker exec -it jellyfin /usr/lib/jellyfin-ffmpeg/vainfo
   ```

6. Check the OpenCL runtime status:

   ```shell
   docker exec -it jellyfin /usr/lib/jellyfin-ffmpeg/ffmpeg -v verbose -init_hw_device vaapi=va -init_hw_device opencl@va
   ```

7. Enable QSV or VA-API in Jellyfin and uncheck the unsupported codecs.

#### Linuxserver.io Docker

LSIO Docker images are maintained by [linuxserver.io](https://www.linuxserver.io/), please refer their docs from [GitHub - linuxserver/docker-jellyfin](https://github.com/linuxserver/docker-jellyfin).

:::note

The paths of Jellyfin config and data folders in the official and LSIO Docker images are different. So they cannot be easily exchanged.

:::

#### Kubernetes

This follows the same principles as for the Docker, with one small change that your container within the pod must run as **privileged**.

The devices in Kubernetes are added as host path mounts, they are not separated into separate volumes like in the Docker example.

1. Example Kubernetes (API version 1) configuration file written in YAML:

   ```yaml
   # Example of an incomplete deployment spec
   apiVersion: apps/v1
   kind: Deployment
   metadata: ...
   spec:
     template:
       metadata: ...
       spec:
         securityContext:
           runAsUser: 1000 # Similar to "user: 1000:1000" on Docker
           runAsGroup: 1000
           supplementalGroups:
             - 122 # Change this to match your "render" host group id and remove this comment
         containers:
           - name: 'jellyfin'
             image: ...
             ports: ...
             env: ...
             securityContext:
               privileged: true # Container must run as privileged inside of the pod
             volumeMounts:
               - name: 'render-device'
                 mountPath: '/dev/dri/renderD128'
         volumes:
           - name: 'render-device'
             hostPath:
               path: '/dev/dri/renderD128'
   ```

2. When the pod starts, you can check the QSV and VA-API codecs.

   If you get `error: failed to initialize display`, double check that the `supplementalGroups` are correct.

   ```shell
   kubectl exec <JELLYFIN_POD_NAME> -- /usr/lib/jellyfin-ffmpeg/vainfo
   ```

3. Enable QSV or VA-API in Jellyfin and uncheck the unsupported codecs.

#### LXC And LXD Container

:::caution

This has been tested with LXC 3.0 and may or may not work with older versions.

:::

1. Query the id of the `render` group on the host system.

   :::note

   On some releases, the group may be `video` or `input` instead of `render`.

   :::

   ```shell
   getent group render | cut -d: -f3
   ```

2. Install the required drivers on the host system.

3. Add your GPU to the container:

   ```shell
   lxc config device add <CONTAINER_NAME> gpu gpu gid=<GID_OF_HOST_RENDER_GROUP>
   ```

4. Make sure you have the required devices within the container:

   ```shell
   $ lxc exec jellyfin -- ls -l /dev/dri

   total 0
   crw-rw---- 1 root video 226,   0 Jun  4 02:13 card0
   crw-rw---- 1 root video 226,   0 Jun  4 02:13 controlD64
   crw-rw---- 1 root video 226, 128 Jun  4 02:13 renderD128
   ```

5. Configure Jellyfin to use QSV or VA-API acceleration and change the default GPU `renderD128` if necessary.

#### LXC On Proxmox

1. Make sure your GPU is available as a DRI render device on the Proxmox host, e.g. `/dev/dri/renderD128`.
   If not, [install the necessary drivers](#debian-and-ubuntu-linux) on the host.

2. **Proxmox VE 8 or Newer**:

   Setup a `Device Passthrough` for the render device via the `Resources` section of the web interface.
   Be sure to set the correct GID via the advanced options of the dialog, e.g. `989` for the `render` group.
   GIDs can be looked up in `/etc/group` inside the LXC.

   :::note

   You must be logged in as `root`. Other administrator accounts are not allowed to perform this action.

   :::

   **Proxmox VE 7 or Older**:

   :::note
   - Jellyfin needs to run in a **privileged** LXC container.

   - An existing unprivileged container can be converted to a privileged container by taking a backup and restoring it as privileged.

   :::

   Add your GPU to the container by editing `/etc/pve/lxc/<CONTAINER_ID>.conf`.

   You may need to change the GIDs in the examples below to match those used on your host.

   :::caution

   This has been tested on Proxmox VE 7.1 - on previous versions you may need to change `cgroup2` to `cgroup`.

   :::

   ```conf
   lxc.cgroup2.devices.allow: c 226:0 rwm
   lxc.cgroup2.devices.allow: c 226:128 rwm
   lxc.mount.entry: /dev/dri/renderD128 dev/dri/renderD128 none bind,optional,create=file
   ```

3. Restart your container and [install the required drivers in your container](#configure-on-linux-host).

4. Add the `jellyfin` user to the group you chose in Step 2, i.e. the group that owns the DRI render device inside the LXC.

5. Configure Jellyfin to use QSV or VA-API acceleration and change the default GPU `renderD128` if necessary.

### Verify On Linux

:::note

Root permission is required.

:::

1. Install the `intel-gpu-tools` package **on the host system**, which is used for debugging Intel graphics driver on Linux. The name varies between distros.
   - On Debian & Ubuntu:

     ```shell
     sudo apt update && sudo apt install -y intel-gpu-tools
     ```

   - On Arch Linux:

     ```shell
     sudo pacman -Syu intel-gpu-tools
     ```

2. Play a video in Jellyfin web client and trigger a video transcoding by setting a lower resolution or bitrate.

3. Use `intel_gpu_top` command to check the occupancy of the engines as follows:

   :::note

   Duplicate engine names indicate the GPU may have multiple MFX video engines.

   :::
   - **Render/3D** - 2D/3D engine, QSV VPP or GPGPU workload

   - **Blitter** - Blitter/Copy engine workload

   - **Video** - QSV decoder or encoder workload

   - **VideoEnhance** - QSV VPP processor workload

   - **Compute** - GPGPU or QSV VPP workload (only available on ARC / DG2+)

   ```shell
   sudo intel_gpu_top

   intel-gpu-top: Intel Tigerlake (Gen12) @ /dev/dri/card0 -   86/ 349 MHz;  54% RC6
           441 irqs/s

            ENGINES     BUSY                                                MI_SEMA MI_WAIT
          Render/3D   19.86% |████████▊                                   |      0%      0%
            Blitter    0.00% |                                            |      0%      0%
              Video    2.17% |█                                           |      0%      0%
       VideoEnhance    3.52% |█▋                                          |      0%      0%

      PID              NAME    Render/3D        Blitter          Video        VideoEnhance
   ...
   ```

## Low-Power Encoding

Intel video encoders on Gen 9+ graphics support two encoding modes:

- Low-Power / LP encoding (VDEnc + HuC)

- non Low-Power / LP encoding (PAK + media kernel + VME)

Low-Power encoding can offload the GPU usage with the help of the [HuC firmware](https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git/tree/i915).

This can be useful for speeding up the OpenCL based HDR/DV tone-mapping.

:::tip

More detail information about Intel video hardware can be found [on the Intel media driver repo](https://github.com/intel/media-driver#components-and-features).

:::

### LP Mode Hardware Support

:::note

Gen X refers to [Intel graphics architecture](https://en.wikipedia.org/wiki/Intel_Graphics_Technology) instead of the CPU generation. (i.e. Gen 9 graphics ≠ 9th Gen processors)

:::

- Gen 9.x SKL+ graphics - Support non-LP and LP (H.264 only) encoding.

- Gen 11 ICL graphics - Support both two encoding modes.

- Gen 11 JSL/EHL graphics - Only support LP encoding mode.

- Gen 12 TGL/DG1+ graphics - Support both two encoding modes.

- Gen 12.5 DG2/ARC A-Series - Only support LP encoding mode.

- Gen 12.7 MTL/ARL, Gen 13 (or Gen 20?) LNL/BMG and newer - Only support LP encoding mode.

### LP Mode System Support

- Windows supports two modes by default. No additional configuration is required.

- Linux supports two modes only on Gen 12 ADL+ by default.

  On older platforms LP mode can be configured manually by passing a parameter to the i915 kernel driver.

### Configure And Verify LP Mode On Linux

:::caution

The setup is not necessary unless you are using an Intel **Jasper Lake** or **Elkhart Lake** processor, or you want faster OpenCL tone-mapping speed on Linux.

:::

:::note

Root permission is required.

:::

1. Install the latest linux firmware packages **on the host system**. The name varies between distros.
   - On Debian:

     ```shell
     sudo apt update && sudo apt install -y firmware-intel-graphics
     ```

     Or, if you're on an older debian version :
     ```shell
     sudo apt update && sudo apt install -y firmware-linux-nonfree
     ```

   - On Ubuntu:

     ```shell
     sudo apt update && sudo apt install -y linux-firmware
     ```

   - On Arch Linux:

     ```shell
     sudo pacman -Syu linux-firmware
     ```

   - Pull firmwares from Linux repository directly:

     ```shell
     cd ~/
     git clone --depth=1 https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git
     sudo mkdir -p /usr/lib/firmware
     sudo cp -r linux-firmware/i915 linux-firmware/xe /usr/lib/firmware
     ```

2. Add the required i915 kernel parameter on the host system to enable loading GuC and HuC firmware:
   - Check the kernel module in use, goto step 3 if **xe** kernel driver is in use.

   :::note

   **ARC Battlemage/B-series, Core Ultra 200V-series (Lunar Lake) and newer GPUs (Xe-2 and newer architectures)**, have switch to using the **xe** kernel driver instead of the **i915** driver. This step is no longer relevant.

   :::

   ```shell
   lspci -knn | grep -E "i915|xe|VGA|Display"

   00:02.0 Display controller [0380]: Intel Corporation Alder Lake-P GT2 [Iris Xe Graphics] [8086:46a6] (rev 0c)
           Kernel driver in use: i915
           Kernel modules: i915, xe
   03:00.0 VGA compatible controller [0300]: Intel Corporation DG1 [Iris Xe MAX Graphics] [8086:4905] (rev 01)
           Kernel driver in use: i915
           Kernel modules: i915, xe
   ```

   - Enable GuC loading HuC firmware in **i915** kernel driver:

   :::note

   **DG1, 12th (ADL-P), 13th, 14th generation and ARC Alchemist/A-series GPUs** have enabled `enable_guc=3` by default. This step should be skipped on these GPUs, otherwise you will disable some features that are enabled by default.

   :::

   ```shell
   sudo mkdir -p /etc/modprobe.d
   sudo sh -c "echo 'options i915 enable_guc=2' >> /etc/modprobe.d/i915.conf"
   ```

3. Update the initramfs and grub. The commands varies between distros.
   - On Debian & Ubuntu:

     ```shell
     sudo update-initramfs -u && sudo update-grub
     ```

   - On Arch Linux:

     ```shell
     sudo mkinitcpio -P && sudo update-grub
     ```

4. Reboot the system and check the GuC & HuC status with the following commands, make sure there is no FAIL or ERROR in the outputs.

   ```shell
   sudo reboot
   sudo dmesg | grep -E "i915|xe"
   sudo sh -c "cat /sys/kernel/debug/dri/0/gt*/uc/guc_info"
   sudo sh -c "cat /sys/kernel/debug/dri/0/gt*/uc/huc_info"
   ```

   - If you get a `No such file or directory` error when running the last two commands, try querying a `dri` device with a different number, for example `1`:

     ```shell
     sudo sh -c "cat /sys/kernel/debug/dri/1/gt*/uc/guc_info"
     sudo sh -c "cat /sys/kernel/debug/dri/1/gt*/uc/huc_info"
     ```

   - On very old kernels (4.16-) the last two commands can be like this:

     ```shell
     sudo cat /sys/kernel/debug/dri/0/i915_guc_load_status
     sudo cat /sys/kernel/debug/dri/0/i915_huc_load_status
     ```

5. Now you can safely enable the Intel Low-Power encoder in the Jellyfin dashboard.

:::tip

Extended readings for more distros:

- [Intel graphics - ArchWiki](https://wiki.archlinux.org/title/intel_graphics)

- [skylake-tuning-linux - GitHub](https://gist.github.com/Brainiarc7/aa43570f512906e882ad6cdd835efe57)

:::

---

<!-- source: general/post-install/transcoding/hardware-acceleration/known-issues.md -->

# Known Hardware Acceleration Issues and Limitations

This page lists all known issues and limitations of hardware acceleration with Jellyfin.

## AMD on Windows

1. AMD Radeon RX 5000 and newer RDNA series integrated and discrete GPUs have a Windows graphics driver issue ranging from **Adrenalin 24.1.1 to 24.4.1**. You may experience **playback failure** and observe an **error code of `-60`** in the FFmpeg log when transcoding and playing videos. The driver **Adrenalin 24.5.1** and newer drivers fix this issue.

## AMD on Linux

1. Some Linux distros intentionally disabled the H.264 and HEVC codecs from the Mesa VA-API driver.

   Known affected distros:
   - [Fedora](https://www.phoronix.com/news/Fedora-Disable-Bad-VA-API)

   - [OpenSUSE](https://www.webpronews.com/fedora-and-opensuse-disable-gpu-accelerated-video-over-patent-concerns/)

   - [Manjaro](https://forum.manjaro.org/t/stable-update-2022-12-06-kernels-mesa-plasma-cinnamon-nvidia-libreoffice-pipewire-virtualbox/128453)

   This prevents you from using the AMD VA-API transcoding **on the server system**.

   You can use our Docker image instead or install a third-party Mesa driver package.

   Alternatively, rebuild the Mesa driver with these options added to restore the stripped hardware codecs:

   ```shell
   -D video-codecs=all
   ```

## Intel on Windows

1. Intel 11th Gen and newer UHD, Xe and ARC series integrated and discrete GPUs have a Windows graphics driver issue ranging from **31.0.101.5186 / 31.0.101.5234 to 31.0.101.5534**. You may encounter a **green or blue screen but normal sound** when transcoding and playing HDR videos that **require tone-mapping**. The **31.0.101.5590** and newer drivers fix this issue.

## Intel on Linux

1. Intel Gen 11 [**Jasper Lake**](https://ark.intel.com/content/www/us/en/ark/products/codename/128823/products-formerly-jasper-lake.html) and [**Elkhart Lake**](https://ark.intel.com/content/www/us/en/ark/products/codename/128825/products-formerly-elkhart-lake.html) platforms (e.g. N5095, N5105, N6005, J6412) have quirks when using video encoders on Linux. The [Low-Power Encoding](./intel.md#low-power-encoding) mode MUST be configured and enabled for correct VBR and CBR bitrate control that is required by Jellyfin.
   - Ticket: [https://gitlab.freedesktop.org/drm/intel/-/issues/8080](https://gitlab.freedesktop.org/drm/intel/-/issues/8080)

2. The default kernel 5.15 that comes with Ubuntu 22.04 LTS has a regression on Intel Gen 11 graphics (ICL, JSL and EHL) that prevents you from using the Low-Power encoding mode. Linux 5.16+ is not affected.
   - Ticket: [https://gitlab.freedesktop.org/drm/intel/-/issues/4067](https://gitlab.freedesktop.org/drm/intel/-/issues/4067)

   - Fixed by: [drm/i915/gen11: Moving WAs to icl_gt_workarounds_init()](https://git.kernel.org/pub/scm/linux/kernel/git/torvalds/linux.git/commit/?id=52255ef662a5d490678fbad64a735f88fcba564d)

   - You can fix this by switching to the [Hardware Enablement Stack](https://wiki.ubuntu.com/Kernel/LTSEnablementStack) and rebooting your system

   ```shell
   sudo apt install --install-recommends linux-generic-hwe-22.04
   ```

   This will move you off a 5.15 kernel which could have other implications. If it breaks something you can return to the normal kernel by installing the linux-generic package.

3. The kernel range from 5.18 to 6.1.3 have an issue that locks up and resets the i915 kernel driver when using OpenCL based HDR/DV tone-mapping. Linux 5.18-, 6.0.18+, 6.1.4+ are not affected.
   - Ticket: [https://gitlab.freedesktop.org/drm/intel/-/issues/7627](https://gitlab.freedesktop.org/drm/intel/-/issues/7627)

   - Fixed by: [drm/i915: improve the catch-all evict to handle lock contention](https://git.kernel.org/pub/scm/linux/kernel/git/torvalds/linux.git/commit/?id=3f882f2d4f689627c1566c2c92087bc3ff734953)

4. The current Debian 11 and Ubuntu 22.04 LTS may not have the required GPU firmware for Intel 12th Gen processors and ARC GPU. Ubuntu 22.04 LTS can be switched to use Ubuntu's Hardware Enablement Stack (see #2 above) which uses a newer kernel that supports Intel 12th Gen+ and ARC GPUs.

5. The kernel support for Intel Gen 12 TGL graphics is incomplete before Linux 5.9.

6. The kernel support for Intel Gen 12 DG1 is incomplete before Linux 6.17.

7. The kernel support for Intel Gen 12 ADL graphics is incomplete before Linux 5.17. (ADL-N Refresh N150/N250/N350 iGPU requires Linux 6.9+)

8. The kernel support for Intel Gen 12.5 DG2 / ARC A-series is incomplete before Linux 6.2.

9. The kernel support for Intel Gen 12.7 MTL is incomplete before Linux 6.7.

10. The kernel support for Intel Gen 12.7 ARL is incomplete before Linux 6.11.

11. The kernel support for Intel Gen 13 (or Gen 20?) LNL and BMG / ARC B-series are incomplete before Linux 6.12.

12. The LTS kernel range 6.6.26 - 6.6.32 and the stable kernel range 6.8.5 - 6.9.3 have i915 driver bugs, which may cause problems on Intel Gen 12.5 DG2 / ARC A-series GPUs. If you are affected, please upgrade to kernel 6.6.33+ (LTS) or 6.9.4+. Ubuntu 24.04 with kernel versions 6.8.0-38 thru 6.8.0-41 are also affected by this issue. Upgrade to Ubuntu kernel 6.8.0-44+ if you are on the affected kernels.
    - Issue: [https://github.com/jellyfin/jellyfin/issues/11380](https://github.com/jellyfin/jellyfin/issues/11380)
    - Ubuntu bug: [https://bugs.launchpad.net/ubuntu/+source/linux/+bug/2072755](https://bugs.launchpad.net/ubuntu/+source/linux/+bug/2072755)

13. Intel Compute-Runtime versions starting at 25.18.33578.6 are broken for certain GPUs. The issue has been verified on Arc A series GPUs. If you are using one of the effected models it will be necessary to install the latest known working version of 25.13.33276.16 until the [issue](https://github.com/intel/compute-runtime/issues/831) is fixed. This can effect containers as well, if you are not using the [official image](https://hub.docker.com/r/jellyfin/jellyfin), check your version in container as well.

14. Resizable-BAR is mandatory for hardware acceleration on BMG / ARC B-series cards, or the [media driver will crash the transcoder](https://github.com/intel/media-driver/issues/1893).

15. Intel Compute-Runtime currently uses LLVM 14 for compilation [as seen on the Intel bug report page](https://github.com/intel/intel-graphics-compiler/issues/289), making it unavailable in some distributions like Debian Trixie [as seen on the Debian bug report page](https://bugs.debian.org/cgi-bin/bugreport.cgi?bug=1072376). Intel provided releases [on the Intel GitHub page](https://github.com/intel/compute-runtime/releases) which only require matching a matching libc runtime may be used instead.

## Nvidia

1. Consumer targeted [Geforce and some entry-level Quadro](https://developer.nvidia.com/video-encode-decode-support-matrix) cards have an artificial limit on the number of concurrent NVENC encoding sessions. This restriction can be circumvented by applying an [unofficial patch](https://github.com/keylase/nvidia-patch) to the NVIDIA Linux and Windows driver.

   | NVIDIA driver | NVENC concurrent sessions  |
   | ------------- | -------------------------- |
   | 590 and newer | Up to 12 encoding sessions |
   | 550 to 58x    | Up to 8 encoding sessions  |
   | 530 to 546    | Up to 5 encoding sessions  |
   | pre-530       | Up to 3 encoding sessions  |

2. When using Nvidia GPUs in containers (e.g. Docker, LXC), the container might randomly lose access to the GPU. A few potential workarounds can be found below:
   - [https://github.com/NVIDIA/nvidia-container-toolkit/issues/48](https://github.com/NVIDIA/nvidia-container-toolkit/issues/48)
   - [https://github.com/NVIDIA/nvidia-container-toolkit/issues/538](https://github.com/NVIDIA/nvidia-container-toolkit/issues/538)
   - [https://github.com/ollama/ollama/issues/6928#issuecomment-2586208913](https://github.com/ollama/ollama/issues/6928#issuecomment-2586208913)
3. Docker desktop isn't supported by Nvidia Container Toolkit.
   - [https://github.com/NVIDIA/nvidia-container-toolkit/issues/219#issuecomment-1903941381](https://github.com/NVIDIA/nvidia-container-toolkit/issues/219#issuecomment-1903941381)
     If you need a GUI, use the docker package and podman, or similar.

---

<!-- source: general/post-install/transcoding/hardware-acceleration/nvidia.md -->

# HWA Tutorial On NVIDIA GPU

This tutorial guides you on setting up full video hardware acceleration on NVIDIA GPU via NVENC.

## Acceleration Methods

Hardware accelerated transcoding is supported on NVIDIA GPUs since Maxwell architecture.

On Windows and Linux **NVENC** is the only available method.

The NVENC/NVDEC are the proprietary video codec APIs of NVIDIA GPUs, which can be used with CUDA to achieve full hardware acceleration.

Please refer to [this section](./known-issues.md#nvidia) for known issues and limitations.

:::note

NVENC supports headless server on both Windows and Linux, which means a connected monitor is not required.

:::

## Tone-mapping Methods

Hardware accelerated HDR/DV to SDR tone-mapping is supported on **all NVIDIA GPUs that have HEVC 10-bit decoding**.

On Windows and Linux **CUDA** is the only available tone-mapping method. It also supports Dolby Vision P5 and zero-copy.

:::note

The `Enable enhanced NVDEC decoder` feature toggles between the newer NVDEC and the older CUVID decoding processes. Dolby Vision support requires that this option be checked in order to enable NVDEC.

:::

## Select GPU Hardware

For beginners, please refer to the [Hardware Selection Guide](/docs/general/administration/hardware-selection) for tips on selecting hardware. For expert users, please continue reading this section.

:::caution

Most NVIDIA GPUs come with NVENC/NVDEC support but **some low-end and mobile models (e.g. GT1030 and MX450)** are exceptions.

:::

Video codec support can be checked via the [NVIDIA GPU Codec Support Matrix](https://developer.nvidia.com/video-encode-decode-support-matrix) prior to buying a GPU suitable for hardware acceleration.

### Transcode H.264

AVC / H.264 8-bit is still widely used due to its excellent compatibility. All NVIDIA GPUs supporting NVENC/NVDEC can decode and/or encode it.

- **Decoding & Encoding H.264 8-bit** - Any NVIDIA GPU supporting NVENC/NVDEC

- **Decoding & Encoding H.264 10-bit** - Blackwell and newer (WIP, it's not currently enabled in Jellyfin)

### Transcode HEVC

HEVC / H.265 remains the first choice for storing 4K 10-bit, HDR and Dolby Vision video. It has mature software encoding support thanks to [x265](https://x265.readthedocs.io/en/master/), as well as the widely implemented hardware encoding support in most GPUs released after 2016.

Maxwell+ GPUs provide support for HEVC:

- **Decoding & Encoding HEVC 8-bit** - Maxwell 2nd Gen (GM206) and newer

- **Decoding HEVC 10-bit** - Maxwell 2nd Gen (GM206) and newer

- **Encoding HEVC 10-bit** - Pascal and newer

:::note

Note that in Maxwell 2nd Gen series only the GM206 variants provide HEVC 10-bit decoding support. Its successor Pascal has full support for HEVC 10-bit and improved speed and quality.

:::

### Transcode AV1

AV1 is a royalty-free, future-proof video codec. It saves a lot of storage space and network bandwidth due to smaller file size. The downside is that decoding and encoding is very demanding on the CPU. Hardware acceleration makes it possible to transcode AV1 streams on the fly. AV1 encoding is supported in Jellyfin 10.9 and newer.

NVIDIA added support for AV1 acceleration in their latest GPUs:

- **Decoding AV1 8/10-bit** - Ampere and newer

- **Encoding AV1 8/10-bit** - Ada Lovelace and newer

### Transcode Other Codecs

Please refer to these links:

- [NVIDIA GPU Codec Support Matrix](https://developer.nvidia.com/video-encode-decode-support-matrix)

- [NVIDIA Hardware Transcoding Calculator](https://www.elpamsoft.com/?p=Plex-Hardware-Transcoding)

### Speed And Quality

Encoding quality:

- H.264 & HEVC - Blackwell > Ada/Ampere/Turing > Turing TU117/Volta/Pascal > Maxwell

- AV1 - Blackwell > Ada Lovelace

Decoding & Encoding speed within the same generation:

- Multiple NVENC/NVDEC models > Single NVENC/NVDEC models

- High GPU clock speed models > Low GPU clock speed models

- High memory bandwidth models > Low memory bandwidth models

NVENC/NVDEC performance tables:

- [NVENC Performance - NVIDIA Docs](https://docs.nvidia.com/video-technologies/video-codec-sdk/13.0/nvenc-application-note/index.html#nvenc-performance)

- [NVDEC Performance - NVIDIA Docs](https://docs.nvidia.com/video-technologies/video-codec-sdk/13.0/nvdec-application-note/index.html#nvdec-performance)

## Windows Setups

Windows 10 64-bit and newer is recommended. **In Jellyfin 10.11 the minimum required NVIDIA driver version is 522.25**.

### Configure On Windows Host

1. Wipe the old driver with [DDU](https://www.wagnardsoft.com/) if you upgraded from a pre-Maxwell NVIDIA GPU without doing a fresh installation.

2. Clean install the latest driver from [NVIDIA Driver Downloads](https://www.nvidia.com/Download/index.aspx).

3. Enable NVENC in Jellyfin and uncheck the unsupported codecs.

### Configure With Windows Virtualization

NVIDIA Windows driver provides access to the NVENC/NVDEC and CUDA in Windows WSL2 and Docker.

Refer to [Configure On Linux Host](./nvidia.md#configure-on-linux-host) and [Configure With Linux Virtualization](./nvidia.md#configure-with-linux-virtualization).

### Verify On Windows

1. Play a video in the Jellyfin web client and trigger a video transcoding by setting a lower resolution or bitrate.

2. Open the "Task Manager" and navigate to the GPU page.

3. Check the occupancy of the engines as follows.
   - **3D** - 2D/3D engine or CUDA/GPGPU workload

   - **Copy** - Blitter/Copy engine workload

   - **Video Decode** - Video decoder workload

   - **Video Encode** - Video encoder workload

   - **Cuda** - CUDA/GPGPU workload

   ![Verify NVIDIA On Windows](/images/docs/hwa-nvidia-taskmgr.png)

## Linux Setups

A 64-bit Linux distribution is required. **In Jellyfin 10.11 the minimum required NVIDIA driver version is 520.56.06**.

### Configure On Linux Host

#### Debian And Ubuntu Linux

The `jellyfin-ffmpeg*` deb package required by Jellyfin doesn't include any NVIDIA proprietary driver.

You have to install the NVIDIA driver from the distro and configure the permission of the `jellyfin` user.

:::note

Root permission is required.

:::

1. Assuming you have added the jellyfin repository to your apt source list and installed the `jellyfin-server` and `jellyfin-web`.

2. Install the `jellyfin-ffmpeg8` package. Remove the deprecated `jellyfin` meta package if it breaks the dependencies:

   ```shell
   sudo apt update && sudo apt install -y jellyfin-ffmpeg8
   ```

3. Install the NVIDIA proprietary driver by following these links. Then install two extra packages for NVENC and NVDEC support:
   - On Debian: [https://wiki.debian.org/NvidiaGraphicsDrivers](https://wiki.debian.org/NvidiaGraphicsDrivers)

     ```shell
     sudo apt update && sudo apt install -y libnvcuvid1 libnvidia-encode1
     ```

   - On Ubuntu: [https://ubuntu.com/server/docs/nvidia-drivers-installation](https://ubuntu.com/server/docs/nvidia-drivers-installation)

     :::note

     You may need to add the driver version as the suffix of the package name.

     :::

     ```shell
     sudo apt update && sudo apt install -y libnvidia-decode libnvidia-encode
     ```

4. Check the NVIDIA GPU status by using `nvidia-smi`:

   ```shell
   $ nvidia-smi

   +-----------------------------------------------------------------------------+
   | NVIDIA-SMI 520.56.06    Driver Version: 520.56.06    CUDA Version: 11.8     |
   |-------------------------------+----------------------+----------------------+
   | GPU  Name        Persistence-M| Bus-Id        Disp.A | Volatile Uncorr. ECC |
   | Fan  Temp  Perf  Pwr:Usage/Cap|         Memory-Usage | GPU-Util  Compute M. |
   |                               |                      |               MIG M. |
   |===============================+======================+======================|
   |   0  NVIDIA GeForce ...  Off  | 00000000:1C:00.0 Off |                  N/A |
   |  0%   44C    P0    N/A /  75W |      0MiB /  1998MiB |      0%      Default |
   |                               |                      |                  N/A |
   +-------------------------------+----------------------+----------------------+
   ...
   ```

5. Enable NVENC in Jellyfin and uncheck the unsupported codecs.

#### Linux Mint

Linux Mint uses Ubuntu as its package base.

You can follow the configuration steps of [Debian and Ubuntu Linux](./nvidia.md#debian-and-ubuntu-linux) but install all Jellyfin packages `jellyfin-server`, `jellyfin-web` and `jellyfin-ffmpeg8` manually from the [Jellyfin Server Releases Page](https://repo.jellyfin.org/releases/server/). Also make sure you choose the correct codename by following the [official version maps](https://linuxmint.com/download_all.php).

#### Arch Linux

:::note

Root permission is required.

:::

1. Install the Archlinux/extra [`jellyfin-ffmpeg`](https://archlinux.org/packages/extra/x86_64/jellyfin-ffmpeg/) package:

   ```shell
   sudo pacman -Syu jellyfin-ffmpeg
   ```

2. Install the NVIDIA proprietary driver by following the link. Then install an extra package for NVENC and NVDEC support:
   - [https://wiki.archlinux.org/title/NVIDIA#Installation](https://wiki.archlinux.org/title/NVIDIA#Installation)

   ```shell
   sudo pacman -Syu nvidia-utils
   ```

3. Check the NVIDIA GPU status by using `nvidia-smi`:

   ```shell
   nvidia-smi
   ```

4. Enable NVENC in Jellyfin and uncheck the unsupported codecs.

#### Other Distros

We provide **portable** [jellyfin-ffmpeg](https://github.com/jellyfin/jellyfin-ffmpeg) binaries for distros that don't have a regular maintainer.

They can be downloaded from one of these links:

- [Jellyfin repository](https://repo.jellyfin.org/releases/ffmpeg/)

- [Releases · jellyfin/jellyfin-ffmpeg · GitHub](https://github.com/jellyfin/jellyfin-ffmpeg/releases)

:::note

Minimum requirements for glibc and Linux versions:

- x86_64 / amd64 - glibc >= 2.28, Linux >= 4.18 (most distros released in 2018 and later)

:::

Extract and install it to the correct path, change the FFmpeg path in the Jellyfin dashboard to match it:

:::note

Root permission is required.

:::

```shell
cd ~/
mkdir -p jellyfin-ffmpeg
wget https://repo.jellyfin.org/releases/ffmpeg/<VERSION>/jellyfin-ffmpeg_<VERSION>_portable_linux64-gpl.tar.xz
tar -xvf jellyfin-ffmpeg_<VERSION>_portable_linux64-gpl.tar.xz -C jellyfin-ffmpeg
sudo mv jellyfin-ffmpeg /usr/lib
sudo ldd -v /usr/lib/jellyfin-ffmpeg/ffmpeg
```

Install the NVIDIA proprietary driver packages and their dependencies that contain these key words:

- NVIDIA NVDEC CUVID - DECODE

- NVIDIA NVENC - ENCODE

### Configure With Linux Virtualization

#### Official Docker

The official Docker image doesn't include any NVIDIA proprietary driver.

You have to install the NVIDIA driver and NVIDIA Container Toolkit on the host system to allow Docker access to your GPU.

:::note

Root permission is required.

:::

1. Install the NVIDIA proprietary driver on the host system. See above instructions.

2. Install the NVIDIA Container Toolkit on the host system by following this link:
   - [https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html)

3. Use the Docker command line **or** docker-compose:
   - Example command line:

     ```shell
     docker run -d \
      --name=jellyfin \
      --volume /path/to/config:/config \
      --volume /path/to/cache:/cache \
      --volume /path/to/media:/media \
      --user 1000:1000 \
      --net=host \
      --restart=unless-stopped \
      --runtime=nvidia \
      --gpus all \
      jellyfin/jellyfin
     ```

   - Example docker-compose configuration file written in YAML:

     ```yaml
     services:
       jellyfin:
         image: jellyfin/jellyfin
         user: 1000:1000
         network_mode: 'host'
         volumes:
           - /path/to/config:/config
           - /path/to/cache:/cache
           - /path/to/media:/media
         runtime: nvidia
         deploy:
           resources:
             reservations:
               devices:
                 - driver: nvidia
                   count: all
                   capabilities: [gpu]
     ```

   :::note

   If you encounter the upstream issue `CUDA_ERROR_NO_DEVICE: no CUDA-capable device is detected`, pass these extra devices to the Docker:

   ```shell
   /dev/nvidia-caps:/dev/nvidia-caps
   /dev/nvidia0:/dev/nvidia0
   /dev/nvidiactl:/dev/nvidiactl
   /dev/nvidia-modeset:/dev/nvidia-modeset
   /dev/nvidia-uvm:/dev/nvidia-uvm
   /dev/nvidia-uvm-tools:/dev/nvidia-uvm-tools
   ```

   :::

4. Add your username to the video group:

   ```shell
   sudo usermod -aG video $USER
   ```

5. Update dynamic links and restart the Docker service:

   ```shell
   docker exec -it --user root jellyfin ldconfig
   sudo systemctl restart docker
   ```

6. Check the NVIDIA GPU's status by using `nvidia-smi`:

   ```shell
   docker exec -it jellyfin nvidia-smi
   ```

7. For trying out the unstable build, change `jellyfin/jellyfin` to `jellyfin/jellyfin:unstable` on your own risk.

8. Enable NVENC in Jellyfin and uncheck the unsupported codecs.

:::note

Note that the official Jellyfin Docker image already sets the required environment variables for NVIDIA GPUs. If you are building your own image don't forget the add two extra environment variables into the Docker configs.

- `NVIDIA_DRIVER_CAPABILITIES=all`

- `NVIDIA_VISIBLE_DEVICES=all`

:::

#### Linuxserver.io Docker

LSIO Docker images are maintained by [linuxserver.io](https://www.linuxserver.io/), please refer their docs from [GitHub - linuxserver/docker-jellyfin](https://github.com/linuxserver/docker-jellyfin).

:::note

The paths of Jellyfin config and data folders in the official and LSIO Docker images are different. So they cannot be easily exchanged.

:::

#### Podman

1. Add the CUDA repo to your package manager.

   Browse the following directory to find the appropriate repository file for your distribution: [CUDA repos](https://developer.download.nvidia.com/compute/cuda/repos/)

   Install the appropriate repository file into your package manager. The way to do this depends on your package manager and OS release. Replace the repo URL in the examples below with the one that is appropriate for you distro.

   a. Fedora, RHEL, CentOS:

   `sudo dnf config-manager addrepo --from-repofile=https://developer.download.nvidia.com/compute/cuda/repos/fedora42/$(uname -m)/cuda-fedora42.repo`

   b. Debian, Ubuntu

   `echo "deb https://developer.download.nvidia.com/compute/cuda/repos/ubuntu2404/x86_64/cuda-ubuntu2404.pin stable main" | sudo tee /etc/apt/sources.list.d/cuda-ubuntu2404.list`

   `sudo apt-get update`

2. Install packages `cuda-toolkit` and `nvidia-container-toolkit-base`

   a. Fedora, RHEL, CentOS:

   `sudo dnf install cuda-toolkit nvidia-container-toolkit-base`

   b. Debian, Ubuntu:

   `sudo apt-get install -y cuda-toolkit nvidia-container-toolkit-base`

3. Generate a CDI specification file.

   `sudo nvidia-ctk cdi generate --output=/etc/cdi/nvidia.yaml`

   See: [Support for Container Device Interface — NVIDIA Container Toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/cdi-support.html)

4. Adapt your podman commandline or systemd container file to use the device: `nvidia.com/gpu=0`

   For example, your podman commandline should now look like this:

   ```sh
   podman run \
    --detach \
    --label "io.containers.autoupdate=registry" \
    --name myjellyfin \
    --publish 8096:8096/tcp \
    --device nvidia.com/gpu=0 \
    # --security-opt label=disable # Only needed for older versions of container-selinux < 2.226
    --rm \
    --user $(id -u):$(id -g) \
    --userns keep-id \
    --environment=JELLYFIN_DATA_DIR=/var/lib/jellyfin
    --environment=JELLYFIN_CONFIG_DIR=/etc/jellyfin
    --environment=JELLYFIN_LOG_DIR=/var/log/jellyfin
    --environment=JELLYFIN_CACHE_DIR=/var/cache/jellyfin
    --volume=/your/path/to/data:/var/lib/jellyfin      # Replace paths with actual paths on your host's filesystem
    --volume=/your/path/to/config:/etc/jellyfin
    --volume=/your/path/to/logs:/var/log/jellyfin
    --volume=/your/path/to/cache:/var/cache/jellyfin
    --mount type=bind,source=/path/to/media,destination=/media,ro=true,relabel=private \
    docker.io/jellyfin/jellyfin:latest
   ```

   Systemd:

   ```sh
   [Unit]
   Description=jellyfin

   [Container]
   Image=docker.io/jellyfin/jellyfin:latest
   AutoUpdate=registry
   PublishPort=8096:8096/tcp
   UserNS=keep-id
   #SecurityLabelDisable=true # Only needed for older versions of container-selinux < 2.226
   AddDevice=nvidia.com/gpu=0
   Environment=JELLYFIN_DATA_DIR=/var/lib/jellyfin
   Environment=JELLYFIN_CONFIG_DIR=/etc/jellyfin
   Environment=JELLYFIN_LOG_DIR=/var/log/jellyfin
   Environment=JELLYFIN_CACHE_DIR=/var/cache/jellyfin
   Volume=/your/path/to/data:/var/lib/jellyfin      # Replace paths with actual paths on your host's filesystem
   Volume=/your/path/to/config:/etc/jellyfin
   Volume=/your/path/to/logs:/var/log/jellyfin
   Volume=/your/path/to/cache:/var/cache/jellyfin

   [Service]
   # Inform systemd of additional exit status
   SuccessExitStatus=0 143

   [Install]
   # Start by default on boot
   WantedBy=default.target
   ```

5. Create the following udev rule to make sure the GPU devices are initialized before the container is started.

   Save the following file as `/etc/udev/rules.d/nvidia.rules` :

   ```shell
   ACTION=="add|bind", ATTR{vendor}=="0x10de", ATTR{class}=="0x03[0-9]*", \
       DRIVER=="nvidia", TEST!="/dev/nvidia-uvm", \
       RUN+="/usr/bin/nvidia-modprobe", \
       RUN+="/usr/bin/nvidia-modprobe -c0 -u", \
       RUN+="/usr/bin/nvidia-modprobe -m"
   ```

#### Other Virtualizations

Other Virtualizations are not verified and may or may not work on NVIDIA GPU.

Refer to the [HWA Tutorial On Intel GPU - Configure With Linux Virtualization](./intel.md#configure-with-linux-virtualization) for more information.

### Verify On Linux

1. Play a video in the Jellyfin web client and trigger a video transcoding by setting a lower resolution or bitrate.

2. Use `nvidia-smi` command to check the occupancy of the NVIDIA GPU and the VRAM usage of each jellyfin-ffmpeg process:

   ```shell
   $ nvidia-smi

   +-----------------------------------------------------------------------------+
   | NVIDIA-SMI 520.56.06    Driver Version: 520.56.06    CUDA Version: 11.8     |
   |-------------------------------+----------------------+----------------------+
   | GPU  Name        Persistence-M| Bus-Id        Disp.A | Volatile Uncorr. ECC |
   | Fan  Temp  Perf  Pwr:Usage/Cap|         Memory-Usage | GPU-Util  Compute M. |
   |                               |                      |               MIG M. |
   |===============================+======================+======================|
   |   0  NVIDIA GeForce ...  Off  | 00000000:1C:00.0 Off |                  N/A |
   | 43%   44C    P2    36W /  75W |    274MiB /  1998MiB |     68%      Default |
   |                               |                      |                  N/A |
   +-------------------------------+----------------------+----------------------+
   +-----------------------------------------------------------------------------+
   | Processes:                                                                  |
   |  GPU   GI   CI        PID   Type   Process name                  GPU Memory |
   |        ID   ID                                                   Usage      |
   |=============================================================================|
   |    0   N/A  N/A      4024      G   /usr/lib/xorg/Xorg                 63MiB |
   |    0   N/A  N/A      5837      C   /usr/lib/jellyfin-ffmpeg/ffmpeg   195MiB |
   +-----------------------------------------------------------------------------+
   ```

---

<!-- source: general/post-install/transcoding/hardware-acceleration/rockchip.md -->

# HWA Tutorial On Rockchip VPU

This tutorial guides you on setting up full video hardware acceleration on Rockchip VPU via RKMPP.

:::warning

RKMPP hardware acceleration requires Jellyfin 10.9 or above.

:::

## Acceleration Methods

Hardware accelerated transcoding is supported and verified with the Rockchip VPU of RK3588/3588S SoC.

Linux is the only supported platform and **RKMPP** is the only available method.

RKMPP in Jellyfin includes two components: MPP and RGA. Jellyfin uses them to achieve a zero-copy transcoding pipeline.

Usually in ARM-based SoCs, the VPU is responsible for decoding and encoding video, while **the GPU is only responsible for graphics and computes**. For example, the **Mali-G610** GPU on the RK3588 SoC is only used for OpenCL-based HDR tone-mapping.

The [MPP](https://github.com/rockchip-linux/mpp) interface is part of the SDK and BSP kernel provided by Rockchip. Its kernel driver and user-mode runtime library are both open source implementations and do not rely on proprietary firmware. Rockchip has experimented with using the upstream V4L2 interface, but it cannot meet Rockchip's actual needs in their products. Until there is a mature transcoding solution in the Linux mainline, users need to use RKMPP.

The [RGA](https://github.com/airockchip/librga) interface is Rockchip's 2D post-processing unit, used for video scaling, pixel format conversion, subtitle burn-in, etc.

:::note

- Unlike NVIDIA NVENC, there is no concurrent encoding sessions limit on Rockchip VPU.

- RKMPP support headless server on Linux, which means a connected monitor is not required.

:::

## Tone-mapping Methods

Hardware accelerated HDR to SDR tone-mapping is **only** supported on **RK3588/3588S SoC due to hardware pixel format limitations**.

**OpenCL** is the only available tone-mapping method. It supports zero-copy.

## Select SoC/VPU Hardware

RK3588/3588S is currently the most recommended SoC. In addition to common codecs, it also supports **10-bit H.264 (High10)** and **AV1 decoding**, and has an H.264/HEVC **encoding speed** of up to **1080p@480fps or 4k@120fps**. Older chips may be supported but we were unable to test, such as RK356x and RK33xx. They have fairly limited encoding resolution support, as well as lacking of hardware HDR tone-mapping support. Best to check the datasheet of Rockchip SoC before purchasing a new SBC for hardware acceleration.

### Transcode H.264

AVC / H.264 8-bit is still widely used due to its excellent compatibility. All Rockchip SoCs that support RKMPP can decode and encode it.

- **Decoding & Encoding H.264 8-bit** - Any Rockchip SoCs supporting RKMPP.

- **Decoding H.264 10-bit** - Almost all Rockchip SoCs from RK33xx onwards.

### Transcode HEVC

HEVC / H.265 remains the first choice for storing 4K 10-bit, HDR and Dolby Vision video. It has mature software encoding support thanks to [x265](https://x265.readthedocs.io/en/master/), as well as the widely implemented hardware encoding support in most GPUs released after 2016.

The HEVC support on Rockchip is complicated:

- **Decoding HEVC 8-bit** - Almost all Rockchip SoCs from RK33xx onwards.

- **Encoding HEVC 8-bit** - Almost all Rockchip SoCs from RK35xx onwards.

- **Decoding HEVC 10-bit** - Almost all Rockchip SoCs from RK33xx onwards.

### Transcode AV1

AV1 is a royalty-free, future-proof video codec. It saves a lot of storage space and network bandwidth due to smaller file size. The downside is that decoding and encoding is very demanding on the CPU. Hardware acceleration makes it possible to transcode AV1 streams on the fly. AV1 encoding support in Jellyfin 10.9 and newer versions.

Rockchip added support for AV1 acceleration in their latest SoCs:

- **Decoding AV1 8/10-bit** - Rockchip RK3588/3588S and RK3576 SoC.

- **Encoding AV1 8/10-bit** - As of the RK3588 series, there is no Rockchip SoC that supports AV1 encoder.

### Transcode Other Codecs

Please refer to these links:

- [GitHub - rockchip-linux/mpp](https://github.com/rockchip-linux/mpp)

### Speed And Quality

- Rk3588/3588S supports up to 1080p@480fps or 4k@120fps transcoding.

- RK3576 has roughly half the transcoding capacity of RK3588. However, due to the pixel format limitations of its RGA hardware, it lacks tone-mapping capabilities.

- RK356x has the resolution limit of the encoder, which is 1080p@100fps. It cannot meet the needs of real-time 4k encoding.

- RK33xx and older are not recommended, their encoders are only H.264 1080p@30fps.

Due to the lack of test devices, we cannot compare the quality differences between different Rockchip SoC generations. Generally speaking, the newer the SoC, the better the encoding quality. From first impression, the VPU on RK3588 series can meet the quality requirements of real-time streaming media very well.

## Linux Setups

A 64-bit Linux distribution is recommended. **The Rockchip BSP kernel (6.1 or 5.10 LTS) is required.**

### Configure On Linux Host

#### Debian And Ubuntu Linux

The `jellyfin-ffmpeg*` deb package required by Jellyfin comes with all necessary user mode Rockchip MPP & RGA drivers.

Besides that you only need to install the OpenCL runtime (libmali) and configure the the device permissions.

:::note

Root permission is required.

:::

1. Assuming you have added the jellyfin repository to your apt source list and installed the `jellyfin-server`, `jellyfin-web` and `jellyfin-ffmpeg8`.

2. Make sure `dma_heap`, `dri`, `mpp_service` and `rga` exist in `/dev`. Otherwise upgrade your BSP kernel to 5.10 LTS and newer.

   ```shell
   $ ls -l /dev | grep -E "mpp|rga|dri|dma_heap"
   drwxr-xr-x  2 root       root          80 Jan  1  1970 dma_heap
   drwxr-xr-x  3 root       root         140 Jan 18 18:50 dri
   crw-rw----  1 root       video   241,   0 Jan 18 18:50 mpp_service
   crw-rw----  1 root       video    10, 122 Jan 18 18:50 rga
   ```

3. Add the following lines into `/etc/udev/rules.d/99-rk-device-permissions.rules`. Restart to make it take effect.

   ```shell
   KERNEL=="mpp_service", MODE="0660", GROUP="video"
   KERNEL=="rga", MODE="0660", GROUP="video"
   KERNEL=="system", MODE="0666", GROUP="video"
   KERNEL=="system-dma32", MODE="0666", GROUP="video"
   KERNEL=="system-uncached", MODE="0666", GROUP="video"
   KERNEL=="system-uncached-dma32", MODE="0666", GROUP="video" RUN+="/usr/bin/chmod a+rw /dev/dma_heap"
   ```

4. Add the `jellyfin` user to the `render` and `video` group, then restart the `jellyfin` service:

   :::note

   On some distros, the group may be `input`.

   :::

   ```shell
   sudo usermod -aG render jellyfin
   sudo usermod -aG video jellyfin
   sudo systemctl restart jellyfin
   ```

5. Install the ARM Mali OpenCL runtime (libmali) on host:

   :::note

   Only needed before using HDR tone-mapping on RK3588/3588S. This is done to ensure that the user space firmware and kernel driver versions match, otherwise OpenCL will not work properly.

   :::
   - For the 6.1 LTS kernel on [Ubuntu-Rockchip](https://github.com/Joshua-Riek/ubuntu-rockchip) & [Armbian](https://github.com/armbian) and the legacy 5.10 LTS kernel, install [v1.9-1-2131373](https://github.com/tsukumijima/libmali-rockchip/releases/download/v1.9-1-2131373/libmali-valhall-g610-g24p0-gbm_1.9-1_arm64.deb).

   - For the 6.1 LTS kernel on other SBC **vendor-made** distros, install [v1.9-1-55611b0](https://github.com/tsukumijima/libmali-rockchip/releases/download/v1.9-1-55611b0/libmali-valhall-g610-g13p0-gbm_1.9-1_arm64.deb).

6. Check the OpenCL runtime status:

   ```shell
   sudo /usr/lib/jellyfin-ffmpeg/ffmpeg -v debug -init_hw_device rkmpp=rk -init_hw_device opencl=ocl@rk

   arm_release_ver: g24p0-00eac0, rk_so_ver: 8
   [AVHWDeviceContext @ 0xaaaae8321360] 1 OpenCL platforms found.
   [AVHWDeviceContext @ 0xaaaae8321360] 1 OpenCL devices found on platform "ARM Platform".
   [AVHWDeviceContext @ 0xaaaae8321360] 0.0: ARM Platform / Mali-G610 r0p0
   [AVHWDeviceContext @ 0xaaaae8321360] cl_arm_import_memory found as platform extension.
   [AVHWDeviceContext @ 0xaaaae8321360] cl_khr_image2d_from_buffer found as platform extension.
   [AVHWDeviceContext @ 0xaaaae8321360] DRM to OpenCL mapping on ARM function found (clImportMemoryARM).
   ...
   ```

7. Enable RKMPP in Jellyfin and uncheck the unsupported codecs.

### Configure With Linux Virtualization

Before proceeding, please complete **steps 2 and 5** in the [Configure on Linux Host](#configure-on-linux-host) section above. This applies to both Docker and LXC setups.

#### Official Docker

The official Docker image comes with all necessary user mode Rockchip MPP & RGA & OpenCL drivers.

What you need to do is to pass the **device files** of VPU from host to Docker and enable the **privileged mode**.

:::note

Root permission is required.

:::

1. Use Docker command line: (the extensive device names between `for...done` is used to ensure backward compatibility)

   ```shell
   sudo docker run -d \
    --security-opt systempaths=unconfined \
    --security-opt apparmor=unconfined \
    --name=jellyfin \
    --volume /path/to/config:/config \
    --volume /path/to/cache:/cache \
    --volume /path/to/media:/media \
    --net=host \
    --restart=unless-stopped \
   `for dev in dri dma_heap mali0 rga mpp_service \
      iep mpp-service vpu_service vpu-service \
      hevc_service hevc-service rkvdec rkvenc vepu h265e ; do \
     [ -e "/dev/$dev" ] && echo " --device /dev/$dev"; \
    done` \
    jellyfin/jellyfin
   ```

2. Check the OpenCL runtime status, make sure you have installed the GPU firmware of the libmali.

   :::note

   Only needed before using HDR tone-mapping on RK3588/3588S.

   :::

   ```shell
   # Check the OpenCL (GPU firmware) on host with clinfo
   sudo apt update && sudo apt install -y clinfo && clinfo

   # Check the OpenCL runtime of Docker image with jellyfin-ffmpeg
   sudo docker exec -it jellyfin /usr/lib/jellyfin-ffmpeg/ffmpeg -v debug -init_hw_device rkmpp=rk -init_hw_device opencl=ocl@rk
   ```

3. Enable RKMPP in Jellyfin and uncheck the unsupported codecs.

#### Docker Compose example

This example runs Jellyfin as a non-root user. Complete steps 2 and 3 in the Debian and Ubuntu Linux host setup above to check the device files and configure their permissions. You may need root privileges for those host changes. Adjust the user and group IDs, paths, and timezone in the example to match your system.

Save the following as `docker-compose.yml`:

```yaml
services:
  jellyfin:
    container_name: jellyfin
    image: jellyfin/jellyfin
    security_opt: # enables full access to /sys and /proc not need privileged: true
      - systempaths=unconfined
      - apparmor=unconfined
    user: 1000:100
    environment:
      TZ: Europe/Berlin # Your timezone
      TMPDIR: /config/temp
    volumes:
      - /path/to/config:/config
      - /path/to/cache:/cache
      - type: bind
        source: /path/to/media
        target: /media
    ports:
      - 8096:8096/tcp
      - 7359:7359/udp
    restart: unless-stopped
    devices:
     # Rockchip VPU and GPU devices for hardware transcoding
      - /dev/dri:/dev/dri                 # DRM Dumb Buffer allocator
      - /dev/mali0:/dev/mali0             # Mali GPU
      - /dev/mpp_service:/dev/mpp_service # Rockchip MPP for HW transcoding
      - /dev/rga:/dev/rga                 # Rockchip RGA (2D graphics)
      - /dev/dma_heap:/dev/dma_heap       # DMA_HEAP allocator
    group_add:
      - "44"   # video group  (adjust if different on your system)
      - "993"  # render group (adjust if different on your system)
 ```

Then start Jellyfin with `docker compose up -d`. This works without `sudo` if your user can run Docker and access the mapped devices.

If you are switching an existing Jellyfin container to this Compose setup, make sure the configured user has the required access to the config, cache, and media paths before starting it.

#### LXC (Linux Containers)

This setup might be useful for those, who use RK3588/3588S SoC as [Proxmox](https://www.proxmox.com/en/) host, where LXC is the official and the only supported way of doing lightweight virtualization with the help of system containers (LXC) vs application containers (docker). As of today Proxmox team does not support ARM platforms as hosts - and probably will never do - however successful deployments on ARM devices [are possible](https://github.com/jiangcuo/Proxmox-Port?tab=readme-ov-file).

LXC setup idea is a bit similar to docker - you need to pass the **device files** of VPU from host to LXC and enable the **privileged mode** (see also important "_note_" below about privileged LXC containers).

1. To find the list of device files to pass inside container, use the next one-liner in Linux host:

   ```shell
   for dev in dri dma_heap mali0 rga mpp_service iep mpp-service vpu_service vpu-service hevc_service hevc-service rkvdec rkvenc vepu h265e ; do [ -e "/dev/$dev" ] && echo "device /dev/$dev";  done
   ```

   ```shell
   device /dev/dri
   device /dev/dma_heap
   device /dev/mali0
   device /dev/rga
   device /dev/mpp_service
   ```

   Example of the minimum required extra (not full) container configuration to make VPU hardware acceleration working is presented below:

   ```shell
   lxc.mount.entry: /dev/dri dev/dri none bind,optional,create=dir
   lxc.mount.entry: /dev/dma_heap dev/dma_heap none bind,optional,create=dir
   lxc.mount.entry: /dev/mpp_service dev/mpp_service none bind,optional,create=file
   lxc.mount.entry: /dev/rga dev/rga none bind,optional,create=file
   lxc.mount.entry: /dev/mali0 dev/mali0 none bind,optional,create=file
   lxc.cgroup2.devices.allow: a
   ```

   Use [lxc.container.conf](https://linuxcontainers.org/lxc/manpages//man5/lxc.container.conf.5.html) man page for reference, what _lxc.mount.entry_ and _lxc.cgroup2.devices_ options are used for.
   If you want - and you have concerns about it - you can replace _lxc.cgroup2.devices.allow: a_ rule with more restricted "_allowlist device program_" (example could be found inside the same man page) enumerating each character VPU device, that container namespace should have access inside the host.

   :::warning

   Privileged LXC containers are considered unsafe by design - read more [on the LXC official documentation](https://linuxcontainers.org/lxc/security/). This guide however does not cover steps required to make jellyfin VPU hardware acceleration working in unprivileged container.

   :::

2. Install supported [jellyfin package](https://jellyfin.org/docs/general/installation/linux) into LXC container or optionally you can even use an official docker image inside LXC container.
3. Verify OpenCL runtime status as following - example is collected from LXC runtime of Ubuntu Jammy - steps are the same as docker deployments:
   - _libmali user-space drivers should be installed inside LXC container, otherwise opencl=ocl@rk device won't be initialized_

   ```shell
   dpkg -l | egrep "libmali|clinfo|jellyfin"
   ```

   ```shell
   ii  clinfo                          3.0.21.02.21-1                          arm64        Query OpenCL system information
   ii  jellyfin                        10.10.1+ubu2204                         all          Jellyfin is the Free Software Media System.
   ii  jellyfin-ffmpeg8                8.1.0-5-jammy                           arm64        Tools for transcoding, streaming and playing of multimedia files
   ii  jellyfin-server                 10.10.1+ubu2204                         arm64        Jellyfin is the Free Software Media System.
   ii  jellyfin-web                    10.10.1+ubu2204                         all          Jellyfin is the Free Software Media System.
   ii  libmali-valhall-g610-g13p0-gbm  1.9-1                                   arm64        Mali GPU User-Space Binary Drivers
   ```

   ```shell
   sudo /usr/lib/jellyfin-ffmpeg/ffmpeg -v debug -init_hw_device rkmpp=rk -init_hw_device opencl=ocl@rk
   ```

   ```shell
   < -- snip -- >
   arm_release_ver: g13p0-01eac0, rk_so_ver: 10
   [AVHWDeviceContext @ 0x55a5b30a00] 1 OpenCL platforms found.
   [AVHWDeviceContext @ 0x55a5b30a00] 1 OpenCL devices found on platform "ARM Platform".
   [AVHWDeviceContext @ 0x55a5b30a00] 0.0: ARM Platform / Mali-G610 r0p0
   [AVHWDeviceContext @ 0x55a5b30a00] cl_arm_import_memory found as platform extension.
   [AVHWDeviceContext @ 0x55a5b30a00] cl_khr_image2d_from_buffer found as platform extension.
   [AVHWDeviceContext @ 0x55a5b30a00] DRM to OpenCL mapping on ARM function found (clImportMemoryARM).
   Successfully parsed a group of options.
   < -- snip -- >
   ```

4. Enable RKMPP in Jellyfin GUI, check supported (and desired) codecs and uncheck the unsupported - see [Select SoC/VPU Hardware](#select-socvpu-hardware) section for more details.

### Verify On Linux

For the BSP kernel **older than 6.1.84**, there is no reliable way to read the load/utilization of the VPU on Rockchip SoC.

But you can still verify this by reading other engines, such as the RGA (2D hwaccel blitter).

:::note

Root permission is required.

:::

1. Play a video in the Jellyfin web client and trigger a video transcoding by setting a lower resolution or bitrate.

2. VPU load/utilization: run `sudo sh -c "echo 1000 > /proc/mpp_service/load_interval" && sudo watch -n 1 cat /proc/mpp_service/load`

   ```shell
   Every 1.0s: cat /proc/mpp_service/load
   fdb51000.avsd-plus        load:   0.00% utilization:   0.00%
   fdb50400.vdpu             load:   0.00% utilization:   0.00%
   fdb50000.vepu             load:   0.00% utilization:   0.00%
   fdb90000.jpegd            load:   0.00% utilization:   0.00%
   fdba0000.jpege-core       load:   0.00% utilization:   0.00%
   fdba4000.jpege-core       load:   0.00% utilization:   0.00%
   fdba8000.jpege-core       load:   0.00% utilization:   0.00%
   fdbac000.jpege-core       load:   0.00% utilization:   0.00%
   fdbb0000.iep              load:   0.00% utilization:   0.00%
   fdbd0000.rkvenc-core      load:  98.26% utilization:  97.25%
   fdbe0000.rkvenc-core      load:  10.78% utilization:  10.69%
   fdc38100.rkvdec-core      load:  17.41% utilization:  17.09%
   fdc48100.rkvdec-core      load:  17.64% utilization:  17.30%
   fdc70000.av1d             load:   0.00% utilization:   0.00%
   ```

3. RGA load: run `sudo watch -n 1 cat /sys/kernel/debug/rkrga/load`

   ```shell
   Every 1.0s: cat /sys/kernel/debug/rkrga/load
   num of scheduler = 3
   ================= load ==================
   scheduler[0]: rga3_core0
            load = 42%
   -----------------------------------
   scheduler[1]: rga3_core1
            load = 27%
   -----------------------------------
   scheduler[2]: rga2
            load = 0%
   -----------------------------------
            process 17: pid = 217002, name: /usr/lib/jellyfin-ffmpeg/ffmpeg ... -init_hw_device rkmpp=rk -hwaccel rkmpp -hwaccel_output_format drm_prime ...
   ```

---

<!-- source: general/post-install/transcoding/index.mdx -->

# Transcoding

These settings will relate to backend options that modify how the server transcodes media. Some improve or change the media quality while others reduce the resources required to transcode the media from its original format.

## Bitrate and Resolution

Transcoding of local sources is always requested by the client. The client will send transcoding profile(s) to the server containing information about its capabilities, such as supported codecs, resolutions, bitrate and additional constraints. The server will then pick the settings with the best quality within its capabilities.

The output resolution is determined by input resolution, input framerate, target output bitrate, input and output codecs, and client constraints. There is no way to manually override the resolution.

## Hardware Acceleration

If your hardware supports this you can enable [hardware acceleration](./hardware-acceleration/index.md) for much faster transcoding. Jellyfin
supports hardware accelerated transcoding on all modern GPUs from Intel, AMD, Nvidia, Apple and Rockchip
if the required hardware is available.

## Thread Count

This option will manually set the number of threads to use when transcoding. If you're not using the server for anything else, it's best to leave this option alone.

## Types of Transcoding

There are four types of playback; three of which involve transcoding. The type being used will be listed in the dashboard when playing a file. They are ordered below from lowest to highest load on the server:

- Direct Play: Delivers the file without transcoding. There is no modification to the file and almost no additional load on the server.
- Remux: Changes the container but leaves both audio and video streams untouched.
- Direct Stream: Transcodes audio but leaves original video untouched.
- Transcode: Transcodes the video stream.

## HDR to SDR Tone-mapping

When the source video is in HDR, it will need to be tone-mapped to SDR when transcoding, as Jellyfin currently
doesn't support HDR to HDR tone-mapping, or passing through HDR metadata. While this can be done in software, it is
very slow, and you may encounter situations where no modern consumer CPUs can transcode in real time. Therefore, a GPU
is always recommended, where even a basic Intel iGPU can handle as much load as a Ryzen 5800X for this use case.
