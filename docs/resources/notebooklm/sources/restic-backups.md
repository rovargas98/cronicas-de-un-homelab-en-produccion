# Restic (v0.20.0) y rest-server (v0.15.0) — Backups, Retención y Append-Only

> Fuentes oficiales: restic/restic@v0.20.0 (9c88ff768f10) convertido RST->MD + restic/rest-server@v0.15.0


<!-- source: restic/030_preparing_a_new_repo.rst -->

# Preparing a new repository

The place where your backups will be saved is called a "repository". This is simply a directory containing a set of subdirectories and files created by restic to store your backups, some corresponding metadata and encryption keys.

To access the repository, a password (also called a key) must be specified. A repository can hold multiple keys that can all be used to access the repository.

This chapter explains how to create ("init") such a repository. The repository can be stored locally, or on some remote server or service. This chapter first covers using a local repository; the remaining sections cover all the other options. You can skip to the next chapter once you've read the relevant section here.

For automated backups, restic supports specifying the repository location in the environment variable `RESTIC_REPOSITORY`. Restic can also read the repository location from a file specified via the `--repository-file` option or the environment variable `RESTIC_REPOSITORY_FILE`. The file must contain a repository location; empty or whitespace-only files are rejected.

For automating the supply of the repository password to restic, several options exist:

- Setting the environment variable `RESTIC_PASSWORD`
- Specifying the path to a file with the password via the option `--password-file` or the environment variable `RESTIC_PASSWORD_FILE`
- Configuring a program to be called when the password is needed via the option `--password-command` or the environment variable `RESTIC_PASSWORD_COMMAND`

The `init` command has an option called `--repository-version` which can be used to explicitly set the version of the new repository. By default, the current stable version is used (see table below). The alias `latest` will always resolve to the latest repository version. Have a look at the [design documentation](https://github.com/restic/restic/blob/master/doc/design.rst) for more details.

The below table shows which restic version is required to use a certain repository version, as well as notable features introduced in the various versions.

| Repository version | Required restic version | Major new features | Comment |
|----|----|----|----|
| `1` | Any |  |  |
| `2` | 0.14.0 or newer | Compression support | Current default |

## Local

In order to create a repository at `/srv/restic-repo`, run the following command and enter the same password twice:

```
$ restic init --repo /srv/restic-repo
enter password for new repository:
enter password again:
created restic repository 085b3c76b9 at /srv/restic-repo
Please note that knowledge of your password is required to access the repository.
Losing your password means that your data is irrecoverably lost.
```

> [!WARNING]
> Remembering your password is important! If you lose it, you won't be able to access data stored in the repository.

> [!WARNING]
> On Linux, storing the backup repository on a CIFS (SMB) share or backing up data from a CIFS share is not recommended due to compatibility issues in older Linux kernels. Either use another backend or set the environment variable `GODEBUG` to `asyncpreemptoff=1`. Refer to GitHub issue `2659` for further explanations.

## SFTP

In order to backup data via SFTP, you must first set up a server with SSH and let it know your public key. Passwordless login is important since automatic backups are not possible if the server prompts for credentials.

Once the server is configured, the setup of the SFTP repository can simply be achieved by changing the URL scheme in the `init` command:

```
$ restic -r sftp:user@host:/srv/restic-repo init
enter password for new repository:
enter password again:
created restic repository f1c6108821 at sftp:user@host:/srv/restic-repo
Please note that knowledge of your password is required to access the repository.
Losing your password means that your data is irrecoverably lost.
```

You can also specify a relative (read: no slash (`/`) character at the beginning) directory, in this case the dir is relative to the remote user's home directory.

Also, if the SFTP server is enforcing domain-confined users, you can specify the user this way: `user@domain@host`.

> [!NOTE]
> Please be aware that SFTP servers do not expand the tilde character (`~`) normally used as an alias for a user's home directory. If you want to specify a path relative to the user's home directory, pass a relative path to the SFTP backend.

If you need to specify a port number or IPv6 address, you'll need to use URL syntax. E.g., the repository `/srv/restic-repo` on `[::1]` (localhost) at port 2222 with username `user` can be specified as

    sftp://user@[::1]:2222//srv/restic-repo

Note the double slash: the first slash separates the connection settings from the path, while the second is the start of the path. To specify a relative path, use one slash.

Alternatively, you can create an entry in the `ssh` configuration file, usually located in your home directory at `~/.ssh/config` or in `/etc/ssh/ssh_config`:

    Host foo
        User bar
        Port 2222

Then use the specified host name `foo` normally (you don't need to specify the user name in this case):

    $ restic -r sftp:foo:/srv/restic-repo init

You can also add an entry with a special host name which does not exist, just for use with restic, and use the `Hostname` option to set the real host name:

    Host restic-backup-host
        Hostname foo
        User bar
        Port 2222

Then use it in the backend specification:

    $ restic -r sftp:restic-backup-host:/srv/restic-repo init

Last, if you'd like to use an entirely different program to create the SFTP connection, you can specify the command to be run with the option `-o sftp.command="foobar"`. Alternatively, `-o sftp.args` allows setting the arguments passed to the default SSH command (ignored when `sftp.command` is set)

> [!NOTE]
> Please be aware that SFTP servers close connections when no data is received by the client. This can happen when restic is processing huge amounts of unchanged data. To avoid this issue add the following lines to the client's .ssh/config file:

    ServerAliveInterval 60
    ServerAliveCountMax 240

## REST Server

In order to backup data to the remote server via HTTP or HTTPS protocol, you must first set up a remote [REST server](https://github.com/restic/rest-server) instance. Once the server is configured, accessing it is achieved by changing the URL scheme like this:

```
$ restic -r rest:http://host:8000/ init
```

Depending on your REST server setup, you can use HTTPS protocol, unix socket, password protection, multiple repositories or any combination of those features. The TCP/IP port is also configurable. Here are some more examples:

```
$ restic -r rest:https://host:8000/ init
$ restic -r rest:https://user:pass@host:8000/ init
$ restic -r rest:https://user:pass@host:8000/my_backup_repo/ init
$ restic -r rest:http+unix:///tmp/rest.socket:/my_backup_repo/ init
```

The server username and password can be specified using environment variables as well:

```
$ export RESTIC_REST_USERNAME=<MY_REST_SERVER_USERNAME>
$ export RESTIC_REST_PASSWORD=<MY_REST_SERVER_PASSWORD>
```

If you use TLS, restic will use the system's CA certificates to verify the server certificate. When the verification fails, restic refuses to proceed and exits with an error. If you have your own self-signed certificate, or a custom CA certificate should be used for verification, you can pass restic the certificate filename via the `--cacert` option. It will then verify that the server's certificate is contained in the file passed to this option, or signed by a CA certificate in the file. In this case, the system CA certificates are not considered at all.

REST server uses exactly the same directory structure as local backend, so you should be able to access it both locally and via HTTP, even simultaneously.

## Amazon S3

Restic can backup data to any Amazon S3 bucket. However, in this case, changing the URL scheme is not enough since Amazon uses special security credentials to sign HTTP requests. Consequently, you must first setup the following environment variables with the credentials you obtained while creating the bucket.

```
$ export AWS_ACCESS_KEY_ID=<MY_ACCESS_KEY>
$ export AWS_SECRET_ACCESS_KEY=<MY_SECRET_ACCESS_KEY>
```

Restic can also read credentials from an AWS shared credentials file. Set `AWS_SHARED_CREDENTIALS_FILE` to its path, or use the default location at `~/.aws/credentials`. When running restic in a container, mount the file read-only and set `AWS_SHARED_CREDENTIALS_FILE` to the path inside the container. Avoid passing secret values in `docker run -e NAME=value` arguments, where they can be exposed in process listings. Docker's `--env-file` option also keeps the values out of command-line arguments.

When using temporary credentials make sure to include the session token via the environment variable `AWS_SESSION_TOKEN`.

You can then easily initialize a repository that uses your Amazon S3 as a backend. Make sure to use the endpoint for the correct region. The example uses `us-east-1`. If the bucket does not exist it will be created in that region:

```
$ restic -r s3:s3.us-east-1.amazonaws.com/bucket_name init
enter password for new repository:
enter password again:
created restic repository eefee03bbd at s3:s3.us-east-1.amazonaws.com/bucket_name
Please note that knowledge of your password is required to access the repository.
Losing your password means that your data is irrecoverably lost.
```

Until version 0.8.0, restic used a default prefix of `restic`, so the files in the bucket were placed in a directory named `restic`. If you want to access a repository created with an older version of restic, specify the path after the bucket name like this:

```
$ restic -r s3:s3.us-east-1.amazonaws.com/bucket_name/restic [...]
```

> [!NOTE]
> restic expects [path-style URLs](https://docs.aws.amazon.com/AmazonS3/latest/userguide/access-bucket-intro.html) like for example `s3.us-west-2.amazonaws.com/bucket_name` for Amazon S3. Virtual-hosted–style URLs like `bucket_name.s3.us-west-2.amazonaws.com`, where the bucket name is part of the hostname are not supported. These must be converted to path-style URLs instead, for example `s3.us-west-2.amazonaws.com/bucket_name`. See below for configuration options for S3-compatible storage from other providers.

## S3-compatible storage

For an S3-compatible storage service that is not Amazon, you can specify the URL to the server like this: `s3:https://server:port/bucket_name`.

You must also set credentials for authentication to the service.

```
$ export AWS_ACCESS_KEY_ID=<YOUR-ACCESS-KEY-ID>
$ export AWS_SECRET_ACCESS_KEY=<YOUR-SECRET-ACCESS-KEY>
$ restic -r s3:https://server:port/bucket_name init
```

If needed, you can manually specify the region to use by either setting the environment variable `AWS_DEFAULT_REGION` or calling restic with an option parameter like `-o s3.region="us-east-1"`. If the region is not specified, the default region `us-east-1` is used.

To select between path-style and virtual-hosted access, the extended option `-o s3.bucket-lookup=auto` can be used. It supports the following values:

- `auto`: Default behavior. Uses `dns` for Amazon and Google endpoints. Uses `path` for all other endpoints
- `dns`: Use virtual-hosted-style bucket access
- `path`: Use path-style bucket access

Amazon's dual-stack endpoints are used by default for AWS regions that have them. VPC interface and gateway endpoints do not support dual-stack, so if restic cannot reach your bucket from inside a VPC, pass `-o s3.disable-dualstack=true`.

Certain S3-compatible servers do not properly implement the `ListObjectsV2` API, most notably Ceph versions before v14.2.5. On these backends, as a temporary workaround, you can provide the `-o s3.list-objects-v1=true` option to use the older `ListObjects` API instead. This option may be removed in future versions of restic.

## Wasabi

S3 storage from [Wasabi](https://wasabi.com) can be used as follows.

- Determine the correct Wasabi service URL for your bucket [here](https://docs.wasabi.com/v1/docs/what-are-the-service-urls-for-wasabi-s-different-storage-regions).
- Set environment variables with the necessary account credentials

```
$ export AWS_ACCESS_KEY_ID=<YOUR-WASABI-ACCESS-KEY-ID>
$ export AWS_SECRET_ACCESS_KEY=<YOUR-WASABI-SECRET-ACCESS-KEY>
$ restic -r s3:https://<WASABI-SERVICE-URL>/<WASABI-BUCKET-NAME> init
```

## Alibaba Cloud (Aliyun) Object Storage System (OSS)

S3 storage from [Alibaba OSS](https://www.alibabacloud.com/product/object-storage-service) can be used as follows.

- Determine the correct [Alibaba OSS region endpoint](https://www.alibabacloud.com/help/en/object-storage-service/latest/regions-and-endpoints) - this will be something like `oss-eu-west-1.aliyuncs.com`
- You will need the region name too - this will be something like `oss-eu-west-1`
- Set environment variables with the necessary account credentials

```
$ export AWS_ACCESS_KEY_ID=<YOUR-OSS-ACCESS-KEY-ID>
$ export AWS_SECRET_ACCESS_KEY=<YOUR-OSS-SECRET-ACCESS-KEY>
$ restic -o s3.bucket-lookup=dns -o s3.region=<OSS-REGION> -r s3:https://<OSS-ENDPOINT>/<OSS-BUCKET-NAME> init
```

## OpenStack Swift

Restic can backup data to an OpenStack Swift container. Because Swift supports various authentication methods, credentials are passed through environment variables. In order to help integration with existing OpenStack installations, the naming convention of those variables follows the official Python Swift client:

```
# For keystone v1 authentication
$ export ST_AUTH=<MY_AUTH_URL>
$ export ST_USER=<MY_USER_NAME>
$ export ST_KEY=<MY_USER_PASSWORD>

# For keystone v2 authentication (some variables are optional)
$ export OS_AUTH_URL=<MY_AUTH_URL>
$ export OS_REGION_NAME=<MY_REGION_NAME>
$ export OS_USERNAME=<MY_USERNAME>
$ export OS_PASSWORD=<MY_PASSWORD>
$ export OS_TENANT_ID=<MY_TENANT_ID>
$ export OS_TENANT_NAME=<MY_TENANT_NAME>

# For keystone v3 authentication (some variables are optional)
$ export OS_AUTH_URL=<MY_AUTH_URL>
$ export OS_REGION_NAME=<MY_REGION_NAME>
$ export OS_USERNAME=<MY_USERNAME>
$ export OS_USER_ID=<MY_USER_ID>
$ export OS_PASSWORD=<MY_PASSWORD>
$ export OS_USER_DOMAIN_NAME=<MY_DOMAIN_NAME>
$ export OS_USER_DOMAIN_ID=<MY_DOMAIN_ID>
$ export OS_PROJECT_NAME=<MY_PROJECT_NAME>
$ export OS_PROJECT_DOMAIN_NAME=<MY_PROJECT_DOMAIN_NAME>
$ export OS_PROJECT_DOMAIN_ID=<MY_PROJECT_DOMAIN_ID>
$ export OS_TRUST_ID=<MY_TRUST_ID>

# For keystone v3 application credential authentication (application credential id)
$ export OS_AUTH_URL=<MY_AUTH_URL>
$ export OS_APPLICATION_CREDENTIAL_ID=<MY_APPLICATION_CREDENTIAL_ID>
$ export OS_APPLICATION_CREDENTIAL_SECRET=<MY_APPLICATION_CREDENTIAL_SECRET>

# For keystone v3 application credential authentication (application credential name)
$ export OS_AUTH_URL=<MY_AUTH_URL>
$ export OS_USERNAME=<MY_USERNAME>
$ export OS_USER_DOMAIN_NAME=<MY_DOMAIN_NAME>
$ export OS_APPLICATION_CREDENTIAL_NAME=<MY_APPLICATION_CREDENTIAL_NAME>
$ export OS_APPLICATION_CREDENTIAL_SECRET=<MY_APPLICATION_CREDENTIAL_SECRET>

# For authentication based on tokens
$ export OS_STORAGE_URL=<MY_STORAGE_URL>
$ export OS_AUTH_TOKEN=<MY_AUTH_TOKEN>
```

Restic should be compatible with an [OpenStack RC file](https://docs.openstack.org/ocata/admin-guide/common/cli-set-environment-variables-using-openstack-rc.html) in most cases.

Once environment variables are set up, a new repository can be created. The name of the Swift container and optional path can be specified. If the container does not exist, it will be created automatically:

```
$ restic -r swift:container_name:/path init   # path is optional
enter password for new repository:
enter password again:
created restic repository eefee03bbd at swift:container_name:/path
Please note that knowledge of your password is required to access the repository.
Losing your password means that your data is irrecoverably lost.
```

The policy of the new container created by restic can be changed using environment variable:

```
$ export SWIFT_DEFAULT_CONTAINER_POLICY=<MY_CONTAINER_POLICY>
```

## Backblaze B2

> [!WARNING]
> Due to issues with error handling in the current B2 library that restic uses, the recommended way to utilize Backblaze B2 is by using its S3-compatible API.
>
> Follow the documentation to [generate S3-compatible access keys](https://www.backblaze.com/docs/cloud-storage-s3-compatible-app-keys) and then setup restic as described at `Amazon S3`. This is expected to work better than using the Backblaze B2 backend directly.
>
> Different from the B2 backend, restic's S3 backend will only hide no longer necessary files. By default, Backblaze B2 retains all of the different versions of the files and "hides" the older versions. Thus, to free space occupied by hidden files, it is **recommended** to use the B2 lifecycle "Keep only the last version of the file". The previous version of the file is "hidden" for one day and then deleted automatically by B2. More details at the [Backblaze documentation](https://www.backblaze.com/docs/cloud-storage-lifecycle-rules).

Restic can backup data to any Backblaze B2 bucket. You need to first setup the following environment variables with the credentials you can find in the dashboard on the "Buckets" page when signed into your B2 account:

```
$ export B2_ACCOUNT_ID=<MY_APPLICATION_KEY_ID>
$ export B2_ACCOUNT_KEY=<MY_APPLICATION_KEY>
```

To get application keys, a user can go to the App Keys section of the Backblaze account portal. You must create a master application key first. From there, you can generate a standard Application Key. Please note that the Application Key should be treated like a password and will only appear once. If an Application Key is forgotten, you must generate a new one.

For more information on application keys, refer to the [Backblaze documentation](https://www.backblaze.com/docs/cloud-storage-application-keys).

> [!NOTE]
> As of version 0.9.2, restic supports both master and non-master [application keys](https://www.backblaze.com/docs/cloud-storage-application-keys). If using a non-master application key, ensure that it is created with at least **read and write** access to the B2 bucket. On earlier versions of restic, a master application key is required.

You can then initialize a repository stored at Backblaze B2. If the bucket does not exist yet and the credentials you passed to restic have the privilege to create buckets, it will be created automatically:

```
$ restic -r b2:bucketname:path/to/repo init
enter password for new repository:
enter password again:
created restic repository eefee03bbd at b2:bucketname:path/to/repo
Please note that knowledge of your password is required to access the repository.
Losing your password means that your data is irrecoverably lost.
```

Note that the bucket name must be unique across all of B2.

The number of concurrent connections to the B2 service can be set with the `-o b2.connections=10` switch. By default, at most five parallel connections are established.

## Microsoft Azure Blob Storage

You can also store backups on Microsoft Azure Blob Storage. Export the Azure Blob Storage account name:

```
$ export AZURE_ACCOUNT_NAME=<ACCOUNT_NAME>
```

For authentication export one of the following variables:

```
# For storage account key
$ export AZURE_ACCOUNT_KEY=<SECRET_KEY>
# For SAS
$ export AZURE_ACCOUNT_SAS=<SAS_TOKEN>
```

For authentication using `az login` ensure the user has the minimum permissions of the role assignment `Storage Blob Data Contributor` on Azure RBAC for the storage account.

```
$ az login
```

Alternatively, if run on Azure, restic will automatically use service accounts configured via the standard environment variables or Workload / Managed Identities.

To enforce the use of the Azure CLI credential when other credentials are present, set the following environment variable:

```
$ export AZURE_FORCE_CLI_CREDENTIAL=true
```

Restic will by default use Azure's global domain `core.windows.net` as endpoint suffix. You can specify other suffixes as follows:

```
$ export AZURE_ENDPOINT_SUFFIX=<ENDPOINT_SUFFIX>
```

Afterwards you can initialize a repository in a container called `foo` in the root path like this:

```
$ restic -r azure:foo:/ init
enter password for new repository:
enter password again:

created restic repository a934bac191 at azure:foo:/
[...]
```

The number of concurrent connections to the Azure Blob Storage service can be set with the `-o azure.connections=10` switch. By default, at most five parallel connections are established.

The access tier of the blobs uploaded to the Azure Blob Storage service can be set with the `-o azure.access-tier=Cool` switch. The allowed values are `Hot`, `Cool` or `Cold`. If unspecified, the default is inferred from the default configured on the storage account.

## Google Cloud Storage

> [!NOTE]
> Google Cloud Storage is not the same service as Google Drive - to use the latter, please see `other-services` for instructions on using the rclone backend.

Restic supports Google Cloud Storage as a backend and connects via a [service account](https://cloud.google.com/iam/docs/service-account-overview).

For normal restic operation, the service account must have the `storage.objects.{create,delete,get,list}` permissions for the bucket. These are included in the "Storage Object Admin" role. `restic init` can create the repository bucket. Doing so requires the `storage.buckets.create` permission ("Storage Admin" role). If the bucket already exists, that permission is unnecessary.

To use the Google Cloud Storage backend, first [create a service account key](https://cloud.google.com/iam/docs/keys-create-delete) and download the JSON credentials file. Second, find the Google Project ID that you can see in the Google Cloud Platform console at the "Storage/Settings" menu. Export the path to the JSON key file and the project ID as follows:

```
$ export GOOGLE_PROJECT_ID=123123123123
$ export GOOGLE_APPLICATION_CREDENTIALS=$HOME/.config/gs-secret-restic-key.json
```

Restic uses Google's client library to generate [default authentication material](https://cloud.google.com/docs/authentication#service-accounts), which means if you're running in Google Container Engine or are otherwise located on an instance with default service accounts then these should work out of the box.

Alternatively, you can specify an existing access token directly:

```
$ export GOOGLE_ACCESS_TOKEN=ya29.a0AfH6SMC78...
```

If `GOOGLE_ACCESS_TOKEN` is set all other authentication mechanisms are disabled. The access token must have at least the `https://www.googleapis.com/auth/devstorage.read_write` scope. Keep in mind that access tokens are short-lived (usually one hour), so they are not suitable if creating a backup takes longer than that, for instance.

Once authenticated, you can use the `gs:` backend type to create a new repository in the bucket `foo` at the root path:

```
$ restic -r gs:foo:/ init
enter password for new repository:
enter password again:

created restic repository bde47d6254 at gs:foo/
[...]
```

The number of concurrent connections to the GCS service can be set with the `-o gs.connections=10` switch. By default, at most five parallel connections are established.

The region, where a bucket should be created, can be specified with the `-o gs.region=us` switch. By default, the region is set to `us`.

## Other Services via rclone

The program [rclone](https://rclone.org/) can be used to access many other different services and store data there. First, you need to install and [configure](https://rclone.org/docs/) rclone. The general backend specification format is `rclone:<remote>:<path>`, the `<remote>:<path>` component will be directly passed to rclone. When you configure a remote named `foo`, you can then call restic as follows to initiate a new repository in the path `bar` in the remote `foo`:

```
$ restic -r rclone:foo:bar init
```

Restic takes care of starting and stopping rclone.

> [!NOTE]
> If you get an error message saying "cannot implicitly run relative executable rclone found in current directory", this means that an rclone executable was found in the current directory. For security reasons restic will not run this implicitly, instead you have to use the `-o rclone.program=./rclone` extended option to override this security check and explicitly tell restic to use the executable.

As a more concrete example, suppose you have configured a remote named `b2prod` for Backblaze B2 with rclone, with a bucket called `yggdrasil`. You can then use rclone to list files in the bucket like this:

```
$ rclone ls b2prod:yggdrasil
```

In order to create a new repository in the root directory of the bucket, call restic like this:

```
$ restic -r rclone:b2prod:yggdrasil init
```

If you want to use the path `foo/bar/baz` in the bucket instead, pass this to restic:

```
$ restic -r rclone:b2prod:yggdrasil/foo/bar/baz init
```

Listing the files of an empty repository directly with rclone should return a listing similar to the following:

```
$ rclone ls b2prod:yggdrasil/foo/bar/baz
    155 bar/baz/config
    448 bar/baz/keys/4bf9c78049de689d73a56ed0546f83b8416795295cda12ec7fb9465af3900b44
```

Rclone can be [configured with environment variables](https://rclone.org/docs/#environment-variables), so for instance configuring a bandwidth limit for rclone can be achieved by setting the `RCLONE_BWLIMIT` environment variable:

```
$ export RCLONE_BWLIMIT=1M
```

For debugging rclone, you can set the environment variable `RCLONE_VERBOSE=2`.

The rclone backend has three additional options:

- `-o rclone.program` specifies the path to rclone, the default value is just `rclone`
- `-o rclone.args` allows setting the arguments passed to rclone, by default this is `serve restic --stdio --b2-hard-delete`
- `-o rclone.timeout` specifies timeout for waiting on repository opening, the default value is `1m`

The reason for the `--b2-hard-delete` parameters can be found in the corresponding GitHub [issue \#1657](https://github.com/restic/restic/pull/1657#issuecomment-377707486).

In order to start rclone, restic will build a list of arguments by joining the following lists (in this order): `rclone.program`, `rclone.args` and as the last parameter the value that follows the `rclone:` prefix of the repository specification.

So, calling restic like this

```
$ restic -o rclone.program="/path/to/rclone" \
  -o rclone.args="serve restic --stdio --bwlimit 1M --b2-hard-delete --verbose" \
  -r rclone:b2:foo/bar
```

runs rclone as follows:

```
$ /path/to/rclone serve restic --stdio --bwlimit 1M --b2-hard-delete --verbose b2:foo/bar
```

Manually setting `rclone.program` also allows running a remote instance of rclone e.g. via SSH on a server, for example:

```
$ restic -o rclone.program="ssh user@remotehost rclone" -r rclone:b2:foo/bar
```

With these options, restic works with local files. It uses rclone and credentials stored on `remotehost` to communicate with B2. All data (except credentials) is encrypted/decrypted locally, then sent/received via `remotehost` to/from B2.

A more advanced version of this setup forbids specific hosts from removing files in a repository. See the [blog post by Simon Ruderich](https://ruderich.org/simon/notes/append-only-backups-with-restic-and-rclone) for details and the documentation for the `forget` command to learn about important security considerations.

The rclone command may also be hard-coded in the SSH configuration or the user's public key, in this case it may be sufficient to just start the SSH connection (and it's irrelevant what's passed after `rclone:` in the repository specification):

```
$ restic -o rclone.program="ssh user@host" -r rclone:x
```

## Password prompt on Windows

At the moment, restic only supports the default Windows console interaction. If you use emulation environments like [MSYS2](https://www.msys2.org/) or [Cygwin](https://www.cygwin.com/), which use terminals like `Mintty` or `rxvt`, you may get a password error.

You can work around this by using a special tool called `winpty` (look [here](https://www.msys2.org/wiki/Porting/) and [here](https://github.com/rprichard/winpty) for detailed information). On MSYS2, you can install `winpty` as follows:

```
$ pacman -S winpty
$ winpty restic -r /srv/restic-repo init
```

## Group accessible repositories

Since restic version 0.14, both local and SFTP repositories can be made accessible to all the members of a given UNIX group on the repository host.

To permit multiple users to use a repository, first run `restic init` to create it, if necessary. Then, some manual intervention is currently required. Run the following commands over the repository files themselves, which give the required permissions (and hints to restic). Thereafter, restic commands can be run against that repository by any member of a given UNIX group.

To allow UNIX group `restic-users` to read and write to a repository at `/srv/restic-repo`, run the following commands:

```
$ chgrp -R restic-users /srv/restic-repo
$ find /srv/restic-repo -type f -exec chmod 440 '{}' \;
$ find /srv/restic-repo -type d -exec chmod 2770 '{}' \;
```

(Internally, the group read permission on the `config` file tells restic to create all future files and directories inside the repository with group-read permission, and the `setgid` mode bit on directories causes restic to set the group of each newly created file to the group of its parent directory. They thus remain accessible to all members of group `restic-users`, regardless of which user created them.)

> [!NOTE]
> To manage who has access to the repository you can use `usermod` on Linux systems.

For a repository accessed via SFTP, note that the user used for the SFTP connection should belong to the appropriate group.

```
$ restic -r sftp:restic@repohost:/srv/restic-repo backup
```

In the example, the command could be run by the local user `root` who can read all the files on the client host, and send them for backup using a remote user `restic` to add them to the repository. In this example, `restic` should be part of the `restic-users` group on `repohost`.

## Repositories with empty password

Restic by default refuses to create or operate on repositories that use an empty password. Since restic 0.17.0, the option `--insecure-no-password` allows disabling this check. Restic will not prompt for a password when using this option. Specifying `--insecure-no-password` while also passing a password to restic via a CLI option or via environment variable results in an error.

For security reasons, the option must always be specified when operating on repositories with an empty password. For example to create a new repository with an empty password, use the following command.

```
restic init --insecure-no-password
```

The `init` and `copy` commands also support the option `--from-insecure-no-password` which applies to the source repository. The `key add` and `key passwd` commands include the `--new-insecure-no-password` option to add or set an empty password.

---

<!-- source: restic/040_backup.rst -->

# Backing up

You can now back up some data. The contents of a directory at a specific point in time is called a "snapshot" in restic. Run the following command and enter the repository password you chose above again:

```
$ restic -r /srv/restic-repo --verbose backup ~/work
open repository
enter password for repository:
repository a14e5863 opened (version 2, compression level auto)
load index files
start scan on [/home/user/work]
start backup on [/home/user/work]
scan finished in 1.837s: 5307 files, 1.720 GiB

Files:        5307 new,     0 changed,     0 unmodified
Dirs:         1867 new,     0 changed,     0 unmodified
Added to the repository: 1.200 GiB (1.103 GiB stored)

processed 5307 files, 1.720 GiB in 0:12
snapshot 40dc1520 saved
```

As you can see, restic created a backup of the directory and was pretty fast! The specific snapshot just created is identified by a sequence of hexadecimal characters, `40dc1520` in this case.

You can see that restic processed 1.720 GiB of data; this is the size of the files and directories in `~/work` on the local file system. It also reports that only 1.200 GiB was added to the repository. This means that some of the data was duplicate and restic was able to efficiently reduce it. The data compression also managed to compress the data down to 1.103 GiB.

If you don't pass the `--verbose` option, restic will print less data. You'll still get a nice live status display that looks like this:

```
[0:34] 2.96%  867 files 5.046 GiB, total 307867 files 170.438 GiB, 0 errors ETA 18:35
```

The progress bar shows, from left to right: elapsed time, progress in percent, the number of files already processed and their size on the local filesystem, followed by the total expected file count and size for the whole backup (these totals come from the initial scan used for progress estimation, which can be disabled with `--no-scan`). Next is a counter for the number of files that caused errors (these are logged above the progress bar), and finally an estimated time of completion. The file paths displayed below the progress bar are the files currently being read by restic.

Be aware that the live status shows the processed files and not the transferred data. Transferred volume might be lower (due to deduplication) or higher.

On Windows, the `--use-fs-snapshot` option will use Windows' Volume Shadow Copy Service (VSS) when creating backups. Restic will transparently create a VSS snapshot for each volume that contains files to backup. Files are read from the VSS snapshot instead of the regular filesystem. This allows to backup files that are exclusively locked by another process during the backup.

You can use the following extended options to change the VSS behavior:

> - `-o vss.timeout` specifies timeout for VSS snapshot creation, default value being 120 seconds
> - `-o vss.exclude-all-mount-points` disable auto snapshotting of all volume mount points
> - `-o vss.exclude-volumes` allows excluding specific volumes or volume mount points from snapshotting
> - `-o vss.provider` specifies VSS provider used for snapshotting

For example a 2.5 minutes timeout with snapshotting of mount points disabled can be specified as:

```
-o vss.timeout=2m30s -o vss.exclude-all-mount-points=true
```

and excluding drive `d:\`, mount point `c:\mnt` and volume `\\?\Volume{04ce0545-3391-11e0-ba2f-806e6f6e6963}\` as:

```
-o vss.exclude-volumes="d:;c:\mnt\;\\?\volume{04ce0545-3391-11e0-ba2f-806e6f6e6963}"
```

VSS provider can be specified by GUID:

```
-o vss.provider={3f900f90-00e9-440e-873a-96ca5eb079e5}
```

or by name:

```
-o vss.provider="Hyper-V IC Software Shadow Copy Provider"
```

Also, `MS` can be used as alias for `Microsoft Software Shadow Copy provider 1.0`.

By default VSS ignores Outlook OST files. This is not a restriction of restic but the default Windows VSS configuration. The files not to snapshot are configured in the Windows registry under the following key:

```
HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\BackupRestore\FilesNotToSnapshot
```

For more details refer to the official Windows documentation e.g. the article `Registry Keys and Values for Backup and Restore`.

If you run the backup command again, restic will create another snapshot of your data, but this time it's even faster and no new data was added to the repository (since all data is already there). This is deduplication at work!

```
$ restic -r /srv/restic-repo --verbose backup ~/work
open repository
enter password for repository:
repository a14e5863 opened (version 2, compression level auto)
load index files
using parent snapshot 40dc1520
start scan on [/home/user/work]
start backup on [/home/user/work]
scan finished in 1.881s: 5307 files, 1.720 GiB

Files:           0 new,     0 changed,  5307 unmodified
Dirs:            0 new,     0 changed,  1867 unmodified
Added to the repository: 0 B   (0 B   stored)

processed 5307 files, 1.720 GiB in 0:03
snapshot 79766175 saved
```

You can even backup individual files in the same repository (not passing `--verbose` means less output):

```
$ restic -r /srv/restic-repo backup ~/work.txt
enter password for repository:
snapshot 249d0210 saved
```

If you're interested in what restic does, pass `--verbose` twice (or `--verbose=2`) to display detailed information about each file and directory restic encounters:

```
$ echo 'more data foo bar' >> ~/work.txt

$ restic -r /srv/restic-repo --verbose --verbose backup ~/work.txt
open repository
enter password for repository:
lock repository
load index files
using parent snapshot f3f8d56b
start scan
start backup
scan finished in 2.115s
modified  /home/user/work.txt, saved in 0.007s (22 B added)
modified  /home/user/, saved in 0.008s (0 B added, 378 B metadata)
modified  /home/, saved in 0.009s (0 B added, 375 B metadata)
processed 22 B in 0:02
Files:           0 new,     1 changed,     0 unmodified
Dirs:            0 new,     2 changed,     0 unmodified
Data Blobs:      1 new
Tree Blobs:      3 new
Added:      1.116 KiB
snapshot 8dc503fc saved
```

In fact several hosts may use the same repository to backup directories and files leading to a greater deduplication.

Now is a good time to run `restic check` to verify that all data is properly stored in the repository. You should run this command regularly to make sure the internal structure of the repository is free of errors.

## File change detection

When restic encounters a file that has already been backed up, whether in the current backup or a previous one, it makes sure the file's content is only stored once in the repository. To do so, it normally has to scan the entire content of the file. Because this can be very expensive, restic also uses a change detection rule based on file metadata to determine whether a file is likely unchanged since a previous backup. If it is, the file is not scanned again.

The previous backup snapshot, called "parent" snapshot in restic terminology, is determined as follows. By default restic groups snapshots by hostname and backup paths, and then selects the latest snapshot in the group that matches the current backup. You can change the selection criteria using the `--group-by` option, which defaults to `host,paths`. To select the latest snapshot with the same paths independent of the hostname, use `paths`. Or, to only consider the hostname and tags, use `host,tags`. Alternatively, it is possible to manually specify a specific parent snapshot using the `--parent` option. Finally, note that one would normally set the `--group-by` option for the `forget` command to the same value.

Change detection is only performed for regular files (not special files, symlinks or directories) that have the exact same path as they did in a previous backup of the same location. If a file or one of its containing directories was renamed, it is considered a different file and its entire contents will be scanned again.

Metadata changes (permissions, ownership, etc.) are always included in the backup, even if file contents are considered unchanged.

On **Unix** (including Linux and Mac), given that a file lives at the same location as a file in a previous backup, the following file metadata attributes have to match for its contents to be presumed unchanged:

- Modification timestamp (mtime).
- Metadata change timestamp (ctime).
- File size.
- Inode number (internal number used to reference a file in a filesystem).

The reason for requiring both mtime and ctime to match is that Unix programs can freely change mtime (and some do). In such cases, a ctime change may be the only hint that a file did change.

The following `restic backup` command line flags modify the change detection rules:

- `--force`: turn off change detection and rescan all files.

- `--ignore-ctime`: require mtime to match, but allow ctime to differ.

- `--ignore-inode`: require mtime to match, but allow inode number  
  and ctime to differ.

The option `--ignore-inode` exists to support FUSE-based filesystems and pCloud, which do not assign stable inodes to files.

Note that the device id of the containing mount point is never taken into account. Device numbers are not stable for removable devices and ZFS snapshots. If you want to force a re-scan in such a case, you can change the mountpoint.

On **Windows**, a file is considered unchanged when its path, size and modification time match, and only `--force` has any effect. The other options are recognized but ignored.

## Skip creating snapshots if unchanged

By default, restic always creates a new snapshot even if nothing has changed compared to the parent snapshot. To omit the creation of a new snapshot in this case, specify the `--skip-if-unchanged` option.

Note that when using absolute paths to specify the backup source, then also changes to the parent folders result in a changed snapshot. For example, a backup of `/home/user/work` will create a new snapshot if the metadata of either `/`, `/home` or `/home/user` change. To avoid this problem run restic from the corresponding folder and use relative paths.

```
$ cd /home/user/work && restic -r /srv/restic-repo backup . --skip-if-unchanged

open repository
enter password for repository:
repository a14e5863 opened (version 2, compression level auto)
load index files
using parent snapshot 40dc1520
start scan on [.]
start backup on [.]
scan finished in 1.814s: 5307 files, 1.720 GiB

Files:           0 new,     0 changed,  5307 unmodified
Dirs:            0 new,     0 changed,  1867 unmodified
Added to the repository: 0 B   (0 B   stored)

processed 5307 files, 1.720 GiB in 0:03
skipped creating snapshot
```

## Absolute and relative paths

Depending on whether absolute or relative paths are used, the folder structure in the resulting snapshot will be different. Absolute paths will contain the full folder structure, starting from the root directory. Relative paths will contain the relative path structure, starting from the current working directory.

The following example shows the result for a backup of the file `/home/user/work.txt` using an absolute path and a relative path. The `ls` command shows the files in the snapshot. Note that the snapshot metadata will always contain the absolute path.

```
$ restic -r /srv/restic-repo backup /home/user/work.txt
[...]
snapshot c0899509 saved

$ restic -r /srv/restic-repo ls c0899509
snapshot c0899509 of [/home/user/work.txt] at 2026-02-01 14:05:20.623159838 +0100 CET by user@host filtered by []:
/home
/home/user
/home/user/work.txt

$ cd /home
$ restic -r /srv/restic-repo backup user/work.txt
[...]
snapshot 90de7fb2 saved

$ restic -r /srv/restic-repo ls
snapshot 90de7fb2 of [/home/user/work.txt] at 2026-02-01 14:07:30.856406104 +0100 CET by user@host filtered by []:
/user
/user/work.txt
```

> [!NOTE]
> When switching between absolute and relative paths, the change detection in restic will not be able to detect unmodified files. This is because the change detection depends on the file path inside the snapshot.

## Dry runs

You can perform a backup in dry run mode to see what would happen without modifying the repository.

- `--dry-run`/`-n` Report what would be done, without writing to the repository

Combined with `--verbose`, you can see a list of changes:

```
$ restic -r /srv/restic-repo backup ~/work --dry-run -vv | grep "added"
modified  /plan.txt, saved in 0.000s (9.110 KiB added)
modified  /archive.tar.gz, saved in 0.140s (25.542 MiB added)
Would be added to the repository: 25.551 MiB
```

## Excluding files

You can exclude folders and files by specifying exclude patterns, currently the exclude options are:

- `--exclude` Specify one or more times to exclude one or more items
- `--iexclude` Same as `--exclude` but ignores the case of paths
- `--exclude-caches` Specify once to exclude a folder's content if it contains [the special CACHEDIR.TAG file](https://bford.info/cachedir/), but keep `CACHEDIR.TAG`.
- `--exclude-file` Specify one or more times to exclude items listed in a given file
- `--iexclude-file` Same as `--exclude-file` but ignores cases like in `--iexclude`
- `--exclude-if-present foo` Specify one or more times to exclude a folder's content if it contains a file called `foo` (optionally having a given header, no wildcards for the file name supported)
- `--exclude-larger-than size` Specify once to exclude files larger than the given size
- `--exclude-cloud-files` Specify once to exclude online-only cloud files (such as OneDrive Files On-Demand, iCloud drive), currently only supported on Windows and macOS

Please see `restic help backup` for more specific information about each exclude option.

> [!NOTE]
> Excludes do not apply to backup sources that were explicitly passed to the <span class="title-ref">backup</span> command. That is `restic backup ~/work.txt` will always backup the file `~/work.txt` independent of any excludes.
>
> This only applies to the exact paths that were explicitly passed to the <span class="title-ref">backup</span> command. Content inside a directory you back up is still filtered by the given excludes.

Suppose you have a file called `excludes.txt` with the following content:

    # exclude go-files
    *.go
    # exclude foo/x/y/z/bar foo/x/bar foo/bar
    foo/**/bar

It can be used like this:

```
$ restic -r /srv/restic-repo backup ~/work --exclude="*.c" --exclude-file=excludes.txt
```

This instructs restic to exclude files matching the following criteria:

- All files matching `*.c` (parameter `--exclude`)
- All files matching `*.go` (second line in `excludes.txt`)
- All files and sub-directories named `bar` which reside somewhere below a directory called `foo` (fourth line in `excludes.txt`)

Patterns use the syntax of the Go function [filepath.Match](https://pkg.go.dev/path/filepath#Match) with the addition of the double-asterisk (`**`) wildcard, and are tested against the full path of a file/dir to be saved, even if restic is passed a relative path to save. Empty lines and lines starting with a `#` are ignored.

Environment variables in exclude files are expanded with [os.ExpandEnv](https://pkg.go.dev/os#ExpandEnv), so `/home/$USER/foo` will be expanded to `/home/bob/foo` for the user `bob`. To get a literal dollar sign, write `$$` to the file - this has to be done even when there's no matching environment variable for the word following a single `$`. Note that tilde (`~`) is not expanded, instead use the `$HOME` or equivalent environment variable (depending on your operating system). For environment variable names with non-alphanumeric characters, enclose the name in curly braces (e.g., `${ProgramFiles(x86)}`). Without braces, the parser stops at the first non-alphanumeric character.

Patterns need to match on complete path components. For example, the pattern `foo`:

- matches `/dir1/foo/dir2/file` and `/dir/foo`
- does not match `/dir/foobar` or `barfoo`

A trailing `/` is ignored, a leading `/` anchors the pattern at the root directory. This means, `/bin` matches `/bin/bash` but does not match `/usr/bin/restic`.

Regular wildcards cannot be used to match over the directory separator `/`, e.g. `b*ash` matches `/bin/bash` but does not match `/bin/ash`. To match across an arbitrary number of subdirectories, use the special `**` wildcard.

The `**` must be a **complete path component** (e.g. `foo/**/bar`, not `foo**` or `foo/**bar`). The pattern `foo/**/bar` matches:

- `/dir1/foo/dir2/bar/file`
- `/foo/bar/file`
- `/tmp/foo/bar`

For example, given the following directory structure:

    /home/user/repos
    ├── repo1
    │   ├── target
    │   └── src
    ├── repo2_workspace
    │   ├── project1
    │   │   ├── target
    │   │   └── src
    │   └── project2
    │       ├── target
    │       └── src
    └── repo3
        ├── bin
        └── src

Using `--exclude '/home/user/repos/**/target'` will exclude all `target` directories at any depth, resulting in the following backup:

    /home/user/repos
    ├── repo1
    │   └── src
    ├── repo2_workspace
    │   ├── project1
    │   │   └── src
    │   └── project2
    │       └── src
    └── repo3
        ├── bin
        └── src

Spaces in patterns listed in an exclude file can be specified verbatim. That is, in order to exclude a file named `foo bar star.txt`, put that just as it reads on one line in the exclude file. Please note that beginning and trailing spaces are trimmed - in order to match these, use e.g. a `*` at the beginning or end of the filename.

Spaces in patterns listed in the other exclude options (e.g. `--exclude` on the command line) are specified in different ways depending on the operating system and/or shell. Restic itself does not need any escaping, but your shell may need some escaping in order to pass the name/pattern as a single argument to restic.

On most Unixy shells, you can either quote or use backslashes. For example:

- `--exclude='foo bar star/foo.txt'`
- `--exclude="foo bar star/foo.txt"`
- `--exclude=foo\ bar\ star/foo.txt`

If a pattern starts with exclamation mark and matches a file that was previously matched by a regular pattern, the match is cancelled. It works similarly to `gitignore`, with the same limitation: once a directory is excluded, it is not possible to include files inside the directory. Here is a complete example to backup a selection of directories inside the home directory. It works by excluding any directory, then selectively add back some of them.

    $HOME/*
    !$HOME/Documents
    !$HOME/code
    !$HOME/.emacs.d
    !$HOME/games
    # [...]
    node_modules
    *~
    *.o
    *.lo
    *.pyc

By specifying the option `--one-file-system` you can instruct restic to only backup files from the file systems the initially specified files or directories reside on. In other words, it will prevent restic from crossing filesystem boundaries and subvolumes when performing a backup. Internally, restic identifies a file's filesystem by the "device ID" that is returned by calling lstat() on the file.

For example, if you backup `/` with this option and you have external media mounted under `/media/usb` then restic will not back up `/media/usb` at all because this is a different filesystem than `/`. Virtual filesystems such as `/proc` are also considered different and thereby excluded when using `--one-file-system`:

```
$ restic -r /srv/restic-repo backup --one-file-system /
```

Please note that this does not prevent you from specifying multiple filesystems on the command line, e.g:

```
$ restic -r /srv/restic-repo backup --one-file-system / /media/usb
```

will back up both the `/` and `/media/usb` filesystems, but will not include other filesystems like `/sys` and `/proc`.

> [!NOTE]
> `--one-file-system` is currently unsupported on Windows, and will cause the backup to immediately fail with an error.

Files larger than a given size can be excluded using the `--exclude-larger-than` option:

```
$ restic -r /srv/restic-repo backup ~/work --exclude-larger-than 1M
```

This excludes files in `~/work` which are larger than 1 MiB from the backup.

The default unit for the size value is bytes, so e.g. `--exclude-larger-than 2048` would exclude files larger than 2048 bytes (2 KiB). To specify other units, suffix the size value with one of `k`/`K` for KiB (1024 bytes), `m`/`M` for MiB (1024^2 bytes), `g`/`G` for GiB (1024^3 bytes) and `t`/`T` for TiB (1024^4 bytes), e.g. `1k`, `10K`, `20m`, `20M`, `30g`, `30G`, `2t` or `2T`).

## Including files

The options `--files-from`, `--files-from-verbatim` and `--files-from-raw` allow you to give restic a file containing lists of file patterns or paths to be backed up. This is useful e.g. when you want to back up files from many different locations, or when you use some other software to generate the list of files to back up.

The argument passed to `--files-from` must be the name of a text file that contains one *pattern* per line. The file must be encoded as UTF-8, or UTF-16 with a byte-order mark. Leading and trailing whitespace is removed from the patterns. Empty lines and lines starting with a `#` are ignored and each pattern is expanded when read, such that special characters in it are expanded according to the syntax described in the documentation of the Go function [filepath.Match](https://pkg.go.dev/path/filepath#Match).

The argument passed to `--files-from-verbatim` must be the name of a text file that contains one *path* per line, e.g. as generated by GNU `find` with the `-print` flag. Unlike `--files-from`, `--files-from-verbatim` does not expand any special characters in the list of paths, does not strip off any whitespace and does not ignore lines starting with a `#`. This option simply reads and uses each line as-is, although empty lines are still ignored. Use this option when you want to backup a list of filenames containing the special characters that would otherwise be expanded when using `--files-from`.

The `--files-from-raw` option is a variant of `--files-from-verbatim` that requires each line in the file to be terminated by an ASCII NUL character (the `\0` zero byte) instead of a newline, so that it can even handle file paths containing newlines in their name or are not encoded as UTF-8 (except on Windows, where the listed filenames must still be encoded in UTF-8). This option is the safest choice when generating the list of filenames from a script (e.g. GNU `find` with the `-print0` flag).

All three options interpret the argument `-` as standard input and will read the list of files/patterns from there instead of a text file.

In all cases, paths may be absolute or relative to `restic backup`'s working directory.

For example, maybe you want to backup files which have a name that matches a certain regular expression pattern (uses GNU `find`):

```
$ find /tmp/some_folder -regex PATTERN -print0 > /tmp/files_to_backup
```

You can then use restic to backup the filtered files:

```
$ restic -r /srv/restic-repo backup --files-from-raw /tmp/files_to_backup
```

You can combine all three options with each other and with the normal file arguments:

```
$ restic backup --files-from /tmp/files_to_backup /tmp/some_additional_file
$ restic backup --files-from /tmp/glob-pattern --files-from-raw /tmp/generated-list /tmp/some_additional_file
```

## Comparing snapshots

Restic has a `diff` command which shows the difference between two snapshots and displays a small statistic, just pass the command two snapshot IDs:

```
$ restic -r /srv/restic-repo diff 5845b002 2ab627a6
comparing snapshot ea657ce5 to 2ab627a6:

M    /restic/cmd_diff.go
+    /restic/foo
M    /restic/restic

Files:           0 new,     0 removed,     2 changed
Dirs:            1 new,     0 removed
Others:          0 new,     0 removed
Data Blobs:     14 new,    15 removed
Tree Blobs:      2 new,     1 removed
  Added:   16.403 MiB
  Removed: 16.402 MiB
```

To only compare files in specific subfolders, you can use the `<snapshot>:<subfolder>` syntax, where `snapshot` is the ID of a snapshot (or the string `latest`) and `subfolder` is a path within the snapshot tree as shown by `restic ls`. For example, to only compare files in the `/restic` folder, you could use the following command:

```
$ restic -r /srv/restic-repo diff 5845b002:/restic 2ab627a6:/restic
```

By default, the `diff` command only lists differences in file contents. The flag `--metadata` shows changes to file metadata, too.

The characters left of the file path show what has changed for this file:

|     |                      |
|-----|----------------------|
| `+` | added                |
| `-` | removed              |
| `T` | entry type changed   |
| `M` | file content changed |
| `U` | metadata changed     |
| `?` | bitrot detected      |

## Backing up special items and metadata

**Symlinks** are archived as symlinks, `restic` does not follow them. When you restore, you get the same symlink again, with the same link target and the same timestamps.

If there is a **bind-mount** below a directory that is to be saved, restic descends into it.

**Device files** are saved and restored as device files. This means that e.g. `/dev/sda` is archived as a block device file and restored as such. This also means that the content of the corresponding disk is not read, at least not from the device file.

**Socket files** are not backed up because they represent active connections by running processes and are only meaningful if created by those processes.

**FIFO files** are backed up, but because their contents are volatile and never stored on disk, only the file system entry and metadata will be backed up.

By default, restic does not save the access time (atime) for any files or other items, since it is not possible to reliably disable updating the access time by restic itself. This means that for each new backup a lot of metadata is written, and the next backup needs to write new metadata again. If you really want to save the access time for files and directories, you can pass the `--with-atime` option to the `backup` command.

Backing up full security descriptors on Windows is only possible when the user has `SeBackupPrivilege` privilege or is running as admin. This is a restriction of Windows not restic. If either of these conditions are not met, only the owner, group and DACL will be backed up.

Note that `restic` does not back up some metadata associated with files. Of particular note are:

- File creation date on Unix platforms
- Inode flags on Unix platforms

## Reading data from a command

Sometimes, it can be useful to directly save the output of a program, for example, `mysqldump` so that the SQL can later be restored. Restic supports this mode of operation; just supply the option `--stdin-from-command` when using the `backup` action, and write the command in place of the files/directories. To prevent restic from interpreting the arguments for the command, make sure to add `--` before the command starts:

```
$ restic -r /srv/restic-repo backup --stdin-from-command -- mysqldump --host example mydb [...]
```

This command creates a new snapshot based on the standard output of `mysqldump`. By default, the command's standard output is saved in a file named `stdin`. A different name can be specified with `--stdin-filename`:

```
$ restic -r /srv/restic-repo backup --stdin-filename production.sql --stdin-from-command -- mysqldump --host example mydb [...]
```

Restic uses the command exit code to determine whether the command succeeded. A non-zero exit code from the command causes restic to cancel the backup. This causes restic to fail with exit code 1. No snapshot will be created in this case.

## Reading data from stdin

> [!WARNING]
> Restic cannot detect if data read from stdin is complete or not. As explained below, this can cause incomplete backup unless additional checks (outside of restic) are configured. If possible, use `--stdin-from-command` instead.

Alternatively, restic supports reading arbitrary data directly from the standard input. Use the option `--stdin` of the `backup` command as follows:

```
# Will not notice failures, see the warning below
$ gzip bigfile.dat | restic -r /srv/restic-repo backup --stdin
```

This creates a new snapshot of the content of `bigfile.dat`. As for `--stdin-from-command`, the default file name is `stdin`; a different name can be specified with `--stdin-filename`.

**Important**: while it is possible to pipe a command output to restic using `--stdin`, doing so is discouraged as it will mask errors from the command, leading to corrupted backups. For example, in the following code block, if `mysqldump` fails to connect to the MySQL database, the restic backup will nevertheless succeed in creating an <span id="empty">empty</span>\_ backup:

```
# Will not notice failures, read the warning above
$ mysqldump [...] | restic -r /srv/restic-repo backup --stdin
```

A simple solution is to use `--stdin-from-command` (see above). If you still need to use the `--stdin` flag, you must use the shell option `set -o pipefail` (so that a non-zero exit code from one of the programs in the pipe makes the whole chain return a non-zero exit code) and you must check the exit code of the pipe and act accordingly (e.g., remove the last backup). Refer to the [Use the Unofficial Bash Strict Mode](http://redsymbol.net/articles/unofficial-bash-strict-mode/) for more details on this.

## Tags for backup

Snapshots can have one or more tags, short strings which add identifying information. Just specify the tags for a snapshot one by one with `--tag`:

```
$ restic -r /srv/restic-repo backup --tag projectX --tag foo --tag bar ~/work
[...]
```

The tags can later be used to keep (or forget) snapshots with the `forget` command. The command `tag` can be used to modify tags on an existing snapshot.

## Scheduling backups

Restic does not have a built-in way of scheduling backups, as it's a tool that runs when executed rather than a daemon. There are plenty of different ways to schedule backup runs on various different platforms, e.g. systemd and cron on Linux/BSD and Task Scheduler in Windows, depending on one's needs and requirements. If you don't want to implement your own scheduling, you can use [resticprofile](https://github.com/creativeprojects/resticprofile/#resticprofile).

When scheduling restic to run recurringly, please make sure to detect already running instances before starting the backup.

## Space requirements

Restic currently assumes that your backup repository has sufficient space for the backup operation you are about to perform. This is a realistic assumption for many cloud providers, but may not be true when backing up to local disks.

Should you run out of space during the middle of a backup, there will be some additional data in the repository, but the snapshot will never be created as it would only be written at the very (successful) end of the backup operation. Previous snapshots will still be there and will still work.

## Exit status codes

Restic returns an exit status code after the backup command is run:

- 0 when the backup was successful (snapshot with all source files created)
- 1 when there was a fatal error (no snapshot created)
- 3 when some source files could not be read (incomplete snapshot with remaining files created)
- further exit codes are documented in `exit-codes`.

Fatal errors occur for example when restic is unable to write to the backup destination, when there are network connectivity issues preventing successful communication, or when an invalid password or command line argument is provided. When restic returns this exit status code, one should not expect a snapshot to have been created.

Source file read errors occur when restic fails to read one or more files or directories that it was asked to back up, e.g. due to permission problems. Restic displays the number of source file read errors that occurred while running the backup. If there are errors of this type, restic will still try to complete the backup run with all the other files, and create a snapshot that then contains all but the unreadable files.

For use of these exit status codes in scripts and other automation tools, see `exit-codes`. To manually inspect the exit code in e.g. Linux, run `echo $?`.

## Environment variables

In addition to command-line options, restic supports passing various options in environment variables. See `environment-variables` for a list.

---

<!-- source: restic/045_working_with_repos.rst -->

# Working with repositories

## Listing all snapshots

Now, you can list all the snapshots stored in the repository. The size column only exists for snapshots created using restic 0.17.0 or later. It reflects the size of the contained files at the time when the snapshot was created. The directory of a snapshot may differ from the directory structure in the snapshot, see `absolute-and-relative-paths` for details.

```
$ restic -r /srv/restic-repo snapshots
enter password for repository:
ID        Date                 Host    Tags   Directory        Size
-------------------------------------------------------------------------
40dc1520  2015-05-08 21:38:30  kasimir        /home/user/work  20.643GiB
79766175  2015-05-08 21:40:19  kasimir        /home/user/work  20.645GiB
bdbd3439  2015-05-08 21:45:17  luigi          /home/art        3.141GiB
590c8fc8  2015-05-08 21:47:38  kazik          /srv             580.200MiB
9f0bc19e  2015-05-08 21:46:11  luigi          /srv             572.180MiB
```

You can filter the listing by directory path:

```
$ restic -r /srv/restic-repo snapshots --path="/srv"
enter password for repository:
ID        Date                 Host    Tags   Directory  Size
-------------------------------------------------------------------
590c8fc8  2015-05-08 21:47:38  kazik          /srv       580.200MiB
9f0bc19e  2015-05-08 21:46:11  luigi          /srv       572.180MiB
```

Or filter by host:

```
$ restic -r /srv/restic-repo snapshots --host luigi
enter password for repository:
ID        Date                 Host    Tags   Directory  Size
-------------------------------------------------------------------
bdbd3439  2015-05-08 21:45:17  luigi          /home/art  3.141GiB
9f0bc19e  2015-05-08 21:46:11  luigi          /srv       572.180MiB
```

Combining filters is also possible.

Furthermore, you can group the output by the same filters (host, paths, tags):

```
$ restic -r /srv/restic-repo snapshots --group-by host

enter password for repository:
snapshots for (host [kasimir])
ID        Date                 Host    Tags   Directory        Size
------------------------------------------------------------------------
40dc1520  2015-05-08 21:38:30  kasimir        /home/user/work  20.643GiB
79766175  2015-05-08 21:40:19  kasimir        /home/user/work  20.645GiB
2 snapshots
snapshots for (host [luigi])
ID        Date                 Host    Tags   Directory  Size
-------------------------------------------------------------------
bdbd3439  2015-05-08 21:45:17  luigi          /home/art  3.141GiB
9f0bc19e  2015-05-08 21:46:11  luigi          /srv       572.180MiB
2 snapshots
snapshots for (host [kazik])
ID        Date                 Host    Tags   Directory  Size
-------------------------------------------------------------------
590c8fc8  2015-05-08 21:47:38  kazik          /srv       580.200MiB
1 snapshots
```

## Listing files in a snapshot

To get a list of the files in a specific snapshot you can use the `ls` command:

```
$ restic ls 073a90db

snapshot 073a90db of [/home/user/work.txt] filtered by [] at 2024-01-21 16:51:18.474558607 +0100 CET:
/home
/home/user
/home/user/work.txt
```

The special snapshot ID `latest` can be used to list files and directories of the latest snapshot in the repository. The `--host` flag can be used in conjunction to select the latest snapshot originating from a certain host only.

```
$ restic ls --host kasimir latest

snapshot 073a90db of [/home/user/work.txt] filtered by [] at 2024-01-21 16:51:18.474558607 +0100 CET:
/home
/home/user
/home/user/work.txt
```

By default, `ls` prints all files in a snapshot.

File listings can optionally be filtered by directories. Any positional arguments after the snapshot ID are interpreted as absolute directory paths, and only files inside those directories will be listed. Files in subdirectories are not listed when filtering by directories. If the `--recursive` flag is used, then subdirectories are also included. Any directory paths specified must be absolute (starting with a path separator); paths use the forward slash '/' as separator.

```
$ restic ls latest /home

snapshot 073a90db of [/home/user/work.txt] filtered by [/home] at 2024-01-21 16:51:18.474558607 +0100 CET:
/home
/home/user
```

```
$ restic ls --recursive latest /home

snapshot 073a90db of [/home/user/work.txt] filtered by [/home] at 2024-01-21 16:51:18.474558607 +0100 CET:
/home
/home/user
/home/user/work.txt
```

To show more details about the files in a snapshot, you can use the `--long` option. The columns include file permissions, UID, GID, file size, modification time and file path. For scripting usage, the `ls` command supports the `--json` flag; the JSON output format is described at `ls json`.

```
$ restic ls --long latest

snapshot 073a90db of [/home/user/work.txt] filtered by [] at 2024-01-21 16:51:18.474558607 +0100 CET:
drwxr-xr-x     0     0      0 2024-01-21 16:50:52 /home
drwxr-xr-x     0     0      0 2024-01-21 16:51:03 /home/user
-rw-r--r--     0     0     18 2024-01-21 16:51:03 /home/user/work.txt
```

NCDU (NCurses Disk Usage) is a tool to analyse disk usage of directories. The `ls` command supports outputting information about a snapshot in the NCDU format using the `--ncdu` option.

You can use it as follows: `restic ls latest --ncdu | ncdu -f -`

You can use the options `--sort` and `--reverse` to tailor `ls` output to your needs. `--sort` can be one of `name | size | time=mtime | atime | ctime | extension`. The default sorting option is `name`. The sorting order can be reversed by specifying `--reverse`.

```
$ restic ls --long latest --sort size --reverse

snapshot 711b0bb6 of [/tmp/restic] at 2025-02-03 08:16:05.310764668 +0000 UTC filtered by []:
-rw-rw-r--  1000  1000  16772 2025-02-03 08:09:11 /tmp/restic/cmd_find.go
-rw-rw-r--  1000  1000   3077 2025-02-03 08:15:46 /tmp/restic/conf.py
-rw-rw-r--  1000  1000   2834 2025-02-03 08:09:35 /tmp/restic/find.go
-rw-rw-r--  1000  1000   1473 2025-02-03 08:15:30 /tmp/restic/010_introduction.rst
drwxrwxr-x  1000  1000      0 2025-02-03 08:15:46 /tmp/restic
dtrwxrwxrwx     0     0      0 2025-02-03 08:14:22 /tmp
```

```
$ restic ls --long latest --sort time

snapshot 711b0bb6 of [/tmp/restic] at 2025-02-03 08:16:05.310764668 +0000 UTC filtered by []:
-rw-rw-r--  1000  1000  16772 2025-02-03 08:09:11 /tmp/restic/cmd_find.go
-rw-rw-r--  1000  1000   2834 2025-02-03 08:09:35 /tmp/restic/find.go
dtrwxrwxrwx     0     0      0 2025-02-03 08:14:22 /tmp
-rw-rw-r--  1000  1000   1473 2025-02-03 08:15:30 /tmp/restic/010_introduction.rst
drwxrwxr-x  1000  1000      0 2025-02-03 08:15:46 /tmp/restic
-rw-rw-r--  1000  1000   3077 2025-02-03 08:15:46 /tmp/restic/conf.py
```

Sorting works with option `--json` as well. Sorting and option `--ncdu` are mutually exclusive. It works also without specifying the option `--long`.

```
$ restic ls latest --sort extension

snapshot 711b0bb6 of [/tmp/restic] at 2025-02-03 08:16:05.310764668 +0000 UTC filtered by []:
/tmp
/tmp/restic
/tmp/restic/cmd_find.go
/tmp/restic/find.go
/tmp/restic/conf.py
/tmp/restic/010_introduction.rst
```

## Copying snapshots between repositories

In case you want to transfer snapshots between two repositories, for example from a local to a remote repository, you can use the `copy` command:

```
$ restic -r /srv/restic-repo-copy copy --from-repo /srv/restic-repo --verbose
repository d6504c63 opened successfully
repository 3dd0878c opened successfully
[0:00] 100.00%  2 / 2 index files loaded
[0:00] 100.00%  7 / 7 index files loaded

snapshot 410b18a2 of [/home/user/work] at 2020-06-09 23:15:57.305305 +0200 CEST by user@kasimir
  copy started, this may take a while...
[0:00] 100.00%  13 / 13 packs copied

snapshot 4e5d5487 of [/home/user/work] at 2020-05-01 22:44:07.012113 +0200 CEST by user@kasimir
skipping snapshot 4e5d5487, was already copied to snapshot 50eb62b7

snapshot 7a746a07 saved, copied from source snapshot 410b18a2
```

The example command copies all snapshots from the source repository `/srv/restic-repo` to the destination repository `/srv/restic-repo-copy`. The destination repository must already exist; when creating it for the first time, use `init --from-repo` with `--copy-chunker-params` as described in `copy-deduplication` below so that deduplication works across both repositories.

Snapshots which have previously been copied between repositories will be skipped by later copy runs. Information about skipped snapshots is only printed when `--verbose` is passed to the command. For efficiency reasons, the snapshots are copied in batches, such that the `snapshot [...] saved` messages can appear some time after the snapshot content was copied.

> [!IMPORTANT]
> This process will have to both download (read) and upload (write) the entire snapshot(s) due to the different encryption keys used in the source and destination repository. This *may incur higher bandwidth usage and costs* than expected during normal backup runs.

> [!IMPORTANT]
> The copying process does not re-chunk files, which may break deduplication between the files copied and files already stored in the destination repository. This means that copied files, which existed in both the source and destination repository, *may occupy up to twice their space* in the destination repository. See below for how to avoid this.

The source repository is specified with `--from-repo` or can be read from a file specified via `--from-repository-file`. Both of these options can also be set as environment variables `$RESTIC_FROM_REPOSITORY` or `$RESTIC_FROM_REPOSITORY_FILE`, respectively. For the source repository the password can be read from a file `--from-password-file` or from a command `--from-password-command`. Alternatively the environment variables `$RESTIC_FROM_PASSWORD_COMMAND` and `$RESTIC_FROM_PASSWORD_FILE` can be used. You can also directly pass the password via `$RESTIC_FROM_PASSWORD`. The key which should be used for decryption can be selected by passing its ID via the flag `--from-key-hint` or the environment variable `$RESTIC_FROM_KEY_HINT`.

> [!NOTE]
> In case the source and destination repository use the same backend, the configuration options and environment variables used to configure the backend may apply to both repositories – for example it might not be possible to specify different accounts for the source and destination repository. You can avoid this limitation by using the rclone backend along with remotes which are configured in rclone.

> [!NOTE]
> If `copy` is aborted, `copy` will resume the interrupted copying when it is run again. It's possible that up to 10 minutes of progress can be lost because the repository index is only updated from time to time.

### Filtering snapshots to copy

The list of snapshots to copy can be filtered by host, path in the backup and/or a comma-separated tag list:

```
$ restic -r /srv/restic-repo-copy copy --from-repo /srv/restic-repo --host luigi --path /srv --tag foo,bar
```

You can also explicitly specify the list of snapshots to copy, in which case only these instead of all snapshots will be copied:

```
$ restic -r /srv/restic-repo-copy copy --from-repo /srv/restic-repo 410b18a2 4e5d5487 latest
```

### Ensuring deduplication for copied snapshots

Even though the copy command can transfer snapshots between arbitrary repositories, deduplication between snapshots from the source and destination repository may not work. To ensure proper deduplication, both repositories have to use the same parameters for splitting large files into smaller chunks, which requires additional setup steps. With the same parameters restic will for both repositories split identical files into identical chunks and therefore deduplication also works for snapshots copied between these repositories.

The chunker parameters are generated once when creating a new (destination) repository. For a copy destination repository, you must instruct restic to initialize it using the same chunker parameters as the source repository:

```
$ restic -r /srv/restic-repo-copy init --from-repo /srv/restic-repo --copy-chunker-params
```

Note that it is not possible to change the chunker parameters of an existing repository.

## Removing files from snapshots

Snapshots sometimes turn out to include more files than intended. Instead of removing the snapshots entirely and running the corresponding backup commands again (which is not always practical after the fact), you can remove the unwanted files from affected snapshots by rewriting them using the `rewrite` command:

```
$ restic -r /srv/restic-repo rewrite --exclude secret-file
repository c881945a opened (repository version 2) successfully

snapshot 6160ddb2 of [/home/user/work] at 2022-06-12 16:01:28.406630608 +0200 CEST by user@kasimir
excluding /home/user/work/secret-file
saved new snapshot b6aee1ff

snapshot 4fbaf325 of [/home/user/work] at 2022-05-01 11:22:26.500093107 +0200 CEST by user@kasimir

modified 1 snapshots

$ restic -r /srv/restic-repo rewrite --exclude secret-file 6160ddb2
repository c881945a opened (repository version 2) successfully

snapshot 6160ddb2 of [/home/user/work] at 2022-06-12 16:01:28.406630608 +0200 CEST by user@kasimir
excluding /home/user/work/secret-file
new snapshot saved as b6aee1ff

modified 1 snapshots
```

The options `--exclude`, `--exclude-file`, `--iexclude` and `--iexclude-file` are supported. They behave the same way as for the backup command, see `backup-excluding-files` for details.

The options `--include`, `--include-file`, `--iinclude` and `--iinclude-file` are supported as well. The `--include` variants allow you to reduce an existing snapshot or a set of snapshots to those files that you are really interested in. An example could be all pictures from a snapshot: `restic rewrite -r ... --iinclude "*.jpg" --iinclude "*.jpeg" --iinclude "*.png"`.

You can rewrite only a subset of snapshots by filtering them the same way as for the `copy` command, see `copy-filtering-snapshots`.

The option `--snapshot-summary` can be used to attach summary data to existing snapshots that do not have this information. When a snapshot summary is created the only fields added are `TotalFilesProcessed` and `TotalBytesProcessed`.

By default, the `rewrite` command will keep the original snapshots and create new ones for every snapshot which was modified during rewriting. The new snapshots are marked with the tag `rewrite` to distinguish them from the original, untouched snapshots.

Alternatively, you can use the `--forget` option to immediately remove the original snapshots. In this case, no tag is added to the new snapshots. Please note that this only removes the snapshots and not the actual data stored in the repository. Run the `prune` command afterwards to remove the now unreferenced data (just like when having used the `forget` command).

In order to preview the changes which `rewrite` would make, you can use the `--dry-run` option. This will simulate the rewriting process without actually modifying the repository. Instead restic will only print the actions it would perform.

> [!NOTE]
> The `rewrite` command verifies that it does not modify snapshots in unexpected ways and otherwise fails with the error `cannot encode tree at "[...]" without losing information`. This can occur when rewriting a snapshot created by a newer version of restic or some third-party implementation.
>
> To convert a snapshot into the format expected by the `rewrite` command use `restic -r /srv/restic-repo repair snapshots <snapshotID>`.

## Modifying metadata of snapshots

Sometimes it may be desirable to change the metadata of an existing snapshot. Currently, rewriting the hostname and the time of the backup is supported. This is possible using the `rewrite` command with the option `--new-host` followed by the desired new hostname or the option `--new-time` followed by the desired new timestamp.

```
$ restic -r /srv/restic-repo rewrite --new-host newhost --new-time "1999-01-01 11:11:11"

repository b7dbade3 opened (version 2, compression level auto)
[0:00] 100.00%  1 / 1 index files loaded

snapshot 8ed674f4 of [/path/to/abc.txt] at 2023-11-27 21:57:52.439139291 +0100 CET by user@kasimir
setting time to 1999-01-01 11:11:11 +0100 CET
setting host to newhost
saved new snapshot c05da643

modified 1 snapshots
```

## Checking integrity and consistency

Imagine your repository is saved on a server that has a faulty hard drive, or even worse, attackers get privileged access and modify the files in your repository with the intention to make you restore malicious data:

```
$ echo "boom" > /srv/restic-repo/index/de30f3231ca2e6a59af4aa84216dfe2ef7339c549dc11b09b84000997b139628
```

Trying to restore a snapshot which has been modified as shown above will yield an error:

```
$ restic -r /srv/restic-repo --no-cache restore c23e491f --target /tmp/restore-work
...
Fatal: unable to load index de30f323: load <index/de30f3231c>: invalid data returned
```

In order to detect these things before they become a problem, it's a good idea to regularly use the `check` command to test whether your repository is healthy and consistent, and that your precious backup data is unharmed. There are two types of checks that can be performed:

- Structural consistency and integrity, e.g. snapshots, trees and pack files (default)
- Integrity of the actual data that you backed up (enabled with flags, see below)

To verify the structure of the repository, issue the `check` command. If the repository is damaged like in the example above, `check` will detect this and yield the same error as when you tried to restore:

```
$ restic -r /srv/restic-repo check
...
load indexes
error: error loading index de30f3231ca2e6a59af4aa84216dfe2ef7339c549dc11b09b84000997b139628: LoadRaw(<index/de30f3231c>): invalid data returned

The repository index is damaged and must be repaired. You must run ``restic repair index`` to correct this.

Fatal: repository contains errors
```

> [!WARNING]
> If `check` reports an error in the repository, then you must repair the repository. As long as a repository is damaged, restoring some files or directories will fail. New snapshots are not guaranteed to be restorable either.
>
> For instructions how to repair a damaged repository, see the `troubleshooting` section or follow the instructions provided by the `check` command.

If the repository structure is intact, restic will show that `no errors were found`:

```
$ restic -r /srv/restic-repo check
...
load indexes
check all packs
check snapshots, trees and blobs
no errors were found
```

By default, check creates a new temporary cache directory to verify that the data stored in the repository is intact. To reuse the existing cache, you can use the `--with-cache` flag.

If the cache directory is not explicitly set, then `check` creates its temporary cache directory in the temporary directory, see `temporary_files`. Otherwise, the specified cache directory is used, as described in `caching`.

By default, the `check` command does not verify that the actual pack files on disk in the repository are unmodified, because doing so requires reading a copy of every pack file in the repository. To tell restic to also verify the integrity of the pack files in the repository, use the `--read-data` flag:

```
$ restic -r /srv/restic-repo check --read-data
...
load indexes
check all packs
check snapshots, trees and blobs
read all data
[0:00] 100.00%  3 / 3 items
duration: 0:00
no errors were found
```

> [!NOTE]
> Since `--read-data` has to download all pack files in the repository, beware that it might incur higher bandwidth costs than usual and also that it takes more time than the default `check`.

Alternatively, use the `--read-data-subset` parameter to check only a subset of the repository pack files at a time. It supports three ways to select a subset. One selects a specific part of pack files, the second and third selects a random subset of the pack files by the given percentage or size.

Use `--read-data-subset=n/t` to check a specific part of the repository pack files at a time. The parameter takes two values, `n` and `t`. When the check command runs, all pack files in the repository are logically divided in `t` (roughly equal) groups, and only files that belong to group number `n` are checked. For example, the following commands check all repository pack files over 5 separate invocations:

```
$ restic -r /srv/restic-repo check --read-data-subset=1/5
$ restic -r /srv/restic-repo check --read-data-subset=2/5
$ restic -r /srv/restic-repo check --read-data-subset=3/5
$ restic -r /srv/restic-repo check --read-data-subset=4/5
$ restic -r /srv/restic-repo check --read-data-subset=5/5
```

Use `--read-data-subset=x%` to check a randomly chosen subset of the repository pack files. It takes one parameter, `x`, the percentage of pack files to check as an integer or floating point number. This will not guarantee to cover all available pack files after sufficient runs, but it is easy to automate checking a small subset of data after each backup. For a floating point value the following command may be used:

```
$ restic -r /srv/restic-repo check --read-data-subset=2.5%
```

When checking bigger subsets you most likely want to specify the percentage as an integer:

```
$ restic -r /srv/restic-repo check --read-data-subset=10%
```

Use `--read-data-subset=nS` to check a randomly chosen subset of the repository pack files. It takes one parameter, `nS`, where 'n' is a whole number representing file size and 'S' is the unit of file size (K/M/G/T) of pack files to check. Behind the scenes, the specified size will be converted to percentage of the total repository size. The behaviour of the check command following this conversion will be the same as the percentage option above. For a file size value the following command may be used:

```
$ restic -r /srv/restic-repo check --read-data-subset=50M
$ restic -r /srv/restic-repo check --read-data-subset=10G
```

## Finding things in the repository

The `restic find` command searches for files or directories stored in the repository.

### Finding files and directories

If you want to find files or directories in the repository, you either specify filename(s) or a pattern which represents filename(s). The use of file patterns is described in `backup-excluding-files`. Here is an example:

```
$ restic -r /srv/restic-repo find "0/**/7"
Found matching entries in snapshot 774ebacd from 2026-01-16 09:01:17
/srv/restic-repo/restic/testdata/0/0/9/7
```

> [!WARNING]
> All positional parameters for `restic find` are used as patterns. Quote names with spaces, such as `"file one.bar"`. If in doubt, use a quoted wildcard like `"*.txt"`.

If you know that a particular file pattern is located in a specific snapshot or a set of snapshots, you can limit the search using the `--snapshot` option (may be repeated):

```
$ restic -r /srv/restic-repo find --snapshot latest file1.txt
Found matching entries in snapshot caffee11 from 2026-01-16 09:01:17
/srv/restic-repo/restic/testdata/0/for_cmd_ls/file1.txt
```

> [!NOTE]
> Without `--snapshot`, `find` searches all snapshots. You can narrow your search using the standard filter options `--host`, `--path` and `--tag`.

Another interesting feature of the `find` command is the ability to search for files and directories which have an `inode` modification time in a given time interval, by using the options `--oldest` and `--newest`. You don't have to give both the options, a half open interval is perfectly acceptable. The following example searches for files which have a modification date in the year 2025.

```
$ restic -r /srv/restic-repo find --oldest 2025-01-01 --newest "2025-12-31 23:59:59" "*.txt"
Found matching entries in snapshot dd90f84d from 2026-01-17 17:26:41
/srv/restic-repo/restic/testdata/0/for_cmd_ls/file1.txt
/srv/restic-repo/restic/testdata/0/for_cmd_ls/file2.txt
```

All these commands work in `--json` mode as well, for output details for the various options please refer to `find`.

### Finding blobs, trees, or packfiles

The other options of the `find` command are devoted to finding blobs, trees and packfiles. These are typically not used by the normal user, but can help debugging a problem with restic. See `troubleshooting` for a more automated way to repair repositories.

Just one quick example: if you are looking for specific data blob(s), you can issue the command:

```
$ restic -r /srv/restic-repo find --blob fcd9ec0c
Found blob fcd9ec0c99f7992c184666e3040831b919f3375157bd563a2b65cde1c6789847
 ... in file /srv/restic-repo/restic/testdata/0/0/9/60
     (tree 6409bed28d08898b849ecc4fdf338cdb0d67358619c99e6f6c3b402b1895baf8)
 ... in snapshot 774ebacd (2026-01-16 09:01:17)
```

## Upgrading the repository format version

Repositories created using earlier restic versions use an older repository format version and have to be upgraded to allow using all new features. Upgrading must be done explicitly as a newer repository version increases the minimum restic version required to access the repository. For example the repository format version 2 is only readable using restic 0.14.0 or newer.

Upgrading to repository version 2 is a two step process: first run `migrate upgrade_repo_v2` which will check the repository integrity and then upgrade the repository version. Repository problems must be corrected before the migration will be possible. After the migration is complete, run `prune` to compress the repository metadata. To limit the amount of data rewritten at once, you can use the `prune --max-repack-size size` parameter, see `customize-pruning` for more details.

File contents stored in the repository will not be rewritten, data from new backups will be compressed. Over time more and more of the repository will be compressed. To speed up this process and compress all not yet compressed data, you can run `prune --repack-uncompressed`. When you plan to create your backups with maximum compression, you should also add the `--compression max` flag to the prune command. For already backed up data, the compression level cannot be changed later on.

## Managing local cache directories

The `cache` command lists the local cache directories and can remove stale ones:

```
$ restic cache
Repo ID     Last Used    Old    Size
------------------------------------
604bdfd4    2 days ago   no     1.5 GiB
------------------------------------
1 cache dirs in /home/user/.cache/restic
```

Cache directories that have not been used for 30 days are considered old; the threshold can be changed with `--max-age` (in days). Old cache directories can be removed using `restic cache --cleanup`, which honors `--max-age` too. Pass `--no-size` to skip computing the size of each cache directory.

restic also prints a warning at startup when it finds old cache directories, suggesting `restic cache --cleanup`. To remove old cache directories automatically on every restic run, set the global flag `--cleanup-cache`.

---

<!-- source: restic/050_restore.rst -->

# Restoring from backup

## Restoring from a snapshot

Restoring a snapshot is as easy as it sounds, just use the following command to restore the contents of the latest snapshot to `/tmp/restore`:

```
$ restic -r /srv/restic-repo restore 79766175 --target /tmp/restore
enter password for repository:
restoring snapshot of [/home/user/work] at 2015-05-08 21:40:19.884408621 +0200 CEST to /tmp/restore
```

Use the word `latest` to restore the latest snapshot. You can also combine `latest` with the `--host` and `--path` filters to choose the latest snapshot for a specific host, path or both:

```
$ restic -r /srv/restic-repo restore latest --path /home/art --host luigi --target /tmp/restore
enter password for repository:
restoring snapshot of [/home/art,/home/documents] at 2015-05-08 21:45:17.884408621 +0200 CEST to /tmp/restore
```

Note that the `--path` option is only used to select the snapshot to restore, not to restrict the restore to a subset of files in the snapshot. This means that here the files will be restored to `/tmp/restore/home/art` and `/tmp/restore/home/documents`.

Use either `--exclude` or `--include` to restrict the restore to a subset of files in the snapshot (the two are mutually exclusive). For example, to restore a single file:

```
$ restic -r /srv/restic-repo restore 79766175 --target /tmp/restore --include /home/user/work/foo
enter password for repository:
restoring snapshot of [/home/user/work] at 2015-05-08 21:40:19.884408621 +0200 CEST to /tmp/restore
```

This will restore the file to `/tmp/restore/home/user/work/foo`.

To only restore a specific subfolder, you can use the `<snapshot>:<subfolder>` syntax, where `snapshot` is the ID of a snapshot (or the string `latest`) and `subfolder` is a path within the snapshot tree as shown by `restic ls`. Note that the subfolder syntax also affects options like `--include` and `--exclude`, such that their arguments should be specified relative to `subfolder` (e.g. `/foo` instead of `/home/user/work/foo`).

```
$ restic -r /srv/restic-repo restore 79766175:/home/user/work --target /tmp/restore --include /foo
enter password for repository:
restoring snapshot of [/home/user/work] at 2015-05-08 21:40:19.884408621 +0200 CEST to /tmp/restore
```

This will restore the file `/home/user/work/foo` to `/tmp/restore/foo`.

You can use the command `restic ls latest` or `restic find foo` to find the path to the file within the snapshot. Pass that path to `--include` verbatim when restoring the full snapshot; with `<snapshot>:<subfolder>`, use a path relative to `subfolder` as in the example above.

There are case-insensitive variants of `--exclude` and `--include` called `--iexclude` and `--iinclude`. These options will behave the same way but ignore the casing of paths.

There are also `--include-file`, `--exclude-file`, `--iinclude-file` and `--iexclude-file` flags that read the include and exclude patterns from a file.

Restoring symbolic links on Windows is only possible when the user has the `SeCreateSymbolicLinkPrivilege` privilege or is running as administrator. This is a restriction of Windows, not restic.

Restoring full security descriptors on Windows is only possible when the user has the `SeRestorePrivilege`, `SeSecurityPrivilege` and `SeTakeOwnershipPrivilege` privileges or is running as administrator. This is a restriction of Windows, not restic. If not all of these privileges are available, only the DACL is restored.

By default, restic does not restore files as sparse. Use `restore --sparse` to enable the creation of sparse files if supported by the filesystem. Then restic will restore long runs of zero bytes as holes in the corresponding files. Reading from a hole returns the original zero bytes, but it does not consume disk space. Note that restic does not keep track of which files were originally sparse or at what locations sparse holes were. When restoring, restic will create a sparse hole (by seeking forward instead of writing data) for any range of zeros at the start of a blob. This range can span the entire blob. Because large files result in blobs much larger than file system blocks, restoring a large sparse file with many holes may make it significantly larger than the original sparse file.

### Restoring extended file attributes

By default, all extended attributes for files are restored.

Use either `--exclude-xattr` or `--include-xattr` (not both) to control which extended attributes are restored for files in the snapshot. For example, to restore user and security namespaced extended attributes for files:

```
$ restic -r /srv/restic-repo restore 79766175 --target /tmp/restore --include-xattr user.* --include-xattr security.*
enter password for repository:
restoring snapshot of [/home/user/work] at 2015-05-08 21:40:19.884408621 +0200 CEST to /tmp/restore
```

### Restoring in-place

> [!NOTE]
> Restoring data in-place can leave files in a partially restored state if the `restore` operation is interrupted. To ensure you can revert back to the previous state, create a current `backup` before restoring a different snapshot.

By default, the `restore` command overwrites already existing files at the target directory. This behavior can be configured via the `--overwrite` option. The following values are supported:

- `--overwrite always` (default): always overwrites already existing files. `restore` will verify the existing file content and only restore mismatching parts to minimize downloads. Updates the metadata of all files.
- `--overwrite if-changed`: like the previous case, but speeds up the file content check by assuming that files with matching size and modification time (mtime) are already up to date. In case of a mismatch, the full file content is verified. Updates the metadata of all files.
- `--overwrite if-newer`: only overwrite existing files if the file in the snapshot has a newer modification time (mtime).
- `--overwrite never`: never overwrite existing files.

### Deleting files not in snapshot

When restoring into a directory that already contains files, it can be useful to remove all files that do not exist in the snapshot. For this, pass the `--delete` option to the `restore` command. The command will then **delete all files** from the target directory that do not exist in the snapshot.

> [!WARNING]
> Always use the `--dry-run -vv` option to verify what would be deleted before running the actual command.

When specifying `--include` or `--exclude` options, only files or directories matched by those options will be deleted. For example, the command `restic -r /srv/restic-repo restore 79766175:/home/user/work --target /tmp/restore --include /foo --delete` would only delete files within `/tmp/restore/foo`.

When using `--target` and `--delete` then the `restore` command only works if either an `--include` or `--exclude` option is also specified. This ensures that you cannot accidentally delete the whole system.

The `--delete` option also allows overwriting a non-empty directory if the snapshot contains a file with the same name.

### Dry runs

As restore operations can take a long time, it can be useful to perform a dry-run to see what would be restored without having to run the full restore operation. The restore command supports the `--dry-run` option and prints information about the restored files when specifying `--verbose=2`.

```
$ restic -r /srv/restic-repo restore --target /tmp/restore --dry-run --verbose=2 latest

unchanged /restic/internal/walker/walker.go with size 2.812 KiB
updated   /restic/internal/walker/walker_test.go with size 11.143 KiB
restored  /restic/restic with size 35.318 MiB
restored  /restic
[...]
Summary: Restored 9072 files/dirs (153.597 MiB) in 0:00
```

Files with already up to date content are reported as `unchanged`. Files whose content was modified are `updated` and files that are new are shown as `restored`. Directories and other file types like symlinks are always reported as `restored`.

To reliably determine which files would be updated, a dry-run also verifies the content of already existing files according to the specified overwrite behavior. To skip these checks either specify `--overwrite never` or specify a non-existing `--target` directory.

## Restoring using mount

Browsing your backup as a regular file system is also very easy. First, create a mount point such as `/mnt/restic` and then use the following command to serve the repository with FUSE:

```
$ mkdir /mnt/restic
$ restic -r /srv/restic-repo mount /mnt/restic
enter password for repository:
Now serving /srv/restic-repo at /mnt/restic
Use another terminal or tool to browse the contents of this folder.
When finished, quit with Ctrl-c here or umount the mountpoint.
```

Mounting repositories via FUSE is only possible on Linux, macOS and FreeBSD. On Linux, the `fuse` kernel module needs to be loaded and the `fusermount` command needs to be in the `PATH`. On macOS, you need [FUSE-T](https://www.fuse-t.org/) or [FUSE for macOS](https://osxfuse.github.io/). On FreeBSD, you may need to install FUSE and load the kernel module (`kldload fuse`).

> [!NOTE]
> The mountpoint must not overlap the local repository directory. Using the repository directory itself, a subdirectory of it, or a parent of it as the mountpoint causes the FUSE server to read its own backend files through the new mount and deadlock the kernel. `restic mount` detects this and refuses such mountpoints.

Restic supports storage and preservation of hard links. However, since hard links exist in the scope of a filesystem by definition, restoring hard links from a FUSE mount should be done by a program that preserves hard links. A program that does so is `rsync`, used with the option `--hard-links`.

> [!NOTE]
> `restic mount` is mostly useful if you want to restore just a few files out of a snapshot, or to check which files are contained in a snapshot. To restore many files or a whole snapshot, `restic restore` is the best alternative, often it is *significantly* faster.

## Printing files to stdout

Sometimes it's helpful to print files to stdout so that other programs can read the data directly. This can be achieved by using the `dump` command, like this:

```
$ restic -r /srv/restic-repo dump latest production.sql | mysql
```

If you have saved multiple different things into the same repo, the `latest` snapshot may not be the right one. For example, consider the following snapshots in a repository:

```
$ restic -r /srv/restic-repo snapshots
ID        Date                 Host        Tags        Paths
----------------------------------------------------------------------
562bfc5e  2018-07-14 20:18:01  mopped                  /home/user/file1
bbacb625  2018-07-14 20:18:07  mopped                  /home/other/work
e922c858  2018-07-14 20:18:10  mopped                  /home/other/work
098db9d5  2018-07-14 20:18:13  mopped                  /production.sql
b62f46ec  2018-07-14 20:18:16  mopped                  /home/user/file1
1541acae  2018-07-14 20:18:18  mopped                  /home/other/work
----------------------------------------------------------------------
```

Here, restic would resolve `latest` to the snapshot `1541acae`, which does not contain the file you want to print at all (`production.sql`). In this case, you can pass restic the snapshot ID of the snapshot you like to restore:

```
$ restic -r /srv/restic-repo dump 098db9d5 production.sql | mysql
```

Or you can pass restic a path that should be used for selecting the latest snapshot. The path must match a path printed in the "Paths" column, e.g.:

```
$ restic -r /srv/restic-repo dump --path /production.sql latest production.sql | mysql
```

If a snapshot was backed up using relative paths, then the paths shown in the output of `snapshots` may differ from the path layout inside the snapshot. See `absolute-and-relative-paths` for details. Use `ls` to determine the correct path:

```
$ restic -r /srv/restic-repo ls e922c858
snapshot e922c858 of [/home/other/work] at 2018-07-14 20:18:10.884408621 +0200 CEST by mopped filtered by []:
/other
/other/work
```

You can also `dump` the contents of a whole folder structure to stdout. To retain the information about the files and folders restic will output the contents in the tar (default) or zip format:

```
$ restic -r /srv/restic-repo dump latest /home/other/work > restore.tar
```

```
$ restic -r /srv/restic-repo dump -a zip latest /home/other/work > restore.zip
```

The folder content is then contained at `/home/other/work` within the archive. To include the folder content at the root of the archive, you can use the `<snapshot>:<subfolder>` syntax:

```
$ restic -r /srv/restic-repo dump latest:/home/other/work / > restore.tar
```

You can also `dump` the contents of a selected snapshot and folder structure to a file using the `--target` flag.

```
$ restic -r /srv/restic-repo dump latest / --target /home/linux.user/output.tar -a tar
```

---

<!-- source: restic/060_forget.rst -->

# Removing backup snapshots

All backup space is finite, so restic allows removing old snapshots. This can be done either manually (by specifying a snapshot ID to remove) or by using a policy that describes which snapshots to forget. For all remove operations, two commands need to be called in sequence: `forget` to remove snapshots, and `prune` to remove the remaining data that was referenced only by the removed snapshots. The latter can be automated with the `--prune` option of `forget`, which runs `prune` automatically if any snapshots were actually removed.

Pruning snapshots can be a time-consuming process, depending on the number of snapshots and data to process. During a prune operation, the repository is locked and backups cannot be completed. Please plan your pruning so that there's time to complete it and it doesn't interfere with regular backup runs.

It is advisable to run `restic check` after pruning, to make sure you are alerted, should the internal data structures of the repository be damaged.

## Removing a single snapshot

The command `snapshots` can be used to list all snapshots in a repository like this:

```
$ restic -r /srv/restic-repo snapshots
enter password for repository:
ID        Date                 Host      Tags  Directory
----------------------------------------------------------------------
40dc1520  2015-05-08 21:38:30  kasimir         /home/user/work
79766175  2015-05-08 21:40:19  kasimir         /home/user/work
bdbd3439  2015-05-08 21:45:17  luigi           /home/art
590c8fc8  2015-05-08 21:47:38  kazik           /srv
9f0bc19e  2015-05-08 21:46:11  luigi           /srv
```

In order to remove the snapshot of `/home/art`, use the `forget` command and specify the snapshot ID on the command line:

```
$ restic -r /srv/restic-repo forget bdbd3439
enter password for repository:
removed snapshot bdbd3439
```

Afterwards this snapshot is removed:

```
$ restic -r /srv/restic-repo snapshots
enter password for repository:
ID        Date                 Host     Tags  Directory
----------------------------------------------------------------------
40dc1520  2015-05-08 21:38:30  kasimir        /home/user/work
79766175  2015-05-08 21:40:19  kasimir        /home/user/work
590c8fc8  2015-05-08 21:47:38  kazik          /srv
9f0bc19e  2015-05-08 21:46:11  luigi          /srv
```

But the data that was referenced by files in this snapshot is still stored in the repository. To cleanup unreferenced data, the `prune` command must be run:

```
$ restic -r /srv/restic-repo prune
enter password for repository:
repository 33002c5e opened successfully
loading all snapshots...
loading indexes...
finding data that is still in use for 4 snapshots
[0:00] 100.00%  4 / 4 snapshots
searching used packs...
collecting packs for deletion and repacking
[0:00] 100.00%  5 / 5 packs processed

to repack:            69 blobs / 1.078 MiB
this removes:         67 blobs / 1.047 MiB
to delete:             7 blobs / 25.726 KiB
total prune:          74 blobs / 1.072 MiB
remaining:            16 blobs / 38.003 KiB
unused size after prune: 0 B (0.00% of remaining size)

repacking packs
[0:00] 100.00%  2 / 2 packs repacked
rebuilding index
[0:00] 100.00%  3 / 3 packs processed
deleting obsolete index files
[0:00] 100.00%  3 / 3 files deleted
removing 3 old packs
[0:00] 100.00%  3 / 3 files deleted
done
```

Afterwards the repository is smaller.

You can automate this two-step process by using the `--prune` switch to `forget`:

```
$ restic forget --keep-last 1 --prune
snapshots for host mopped, directories /home/user/work:

keep 1 snapshots:
ID        Date                 Host        Tags        Directory
----------------------------------------------------------------------
4bba301e  2017-02-21 10:49:18  mopped                  /home/user/work

remove 1 snapshots:
ID        Date                 Host        Tags        Directory
----------------------------------------------------------------------
8c02b94b  2017-02-21 10:48:33  mopped                  /home/user/work

1 snapshots have been removed, running prune
loading all snapshots...
loading indexes...
finding data that is still in use for 1 snapshots
[0:00] 100.00%  1 / 1 snapshots
searching used packs...
collecting packs for deletion and repacking
[0:00] 100.00%  5 / 5 packs processed

to repack:           69 blobs / 1.078 MiB
this removes         67 blobs / 1.047 MiB
to delete:            7 blobs / 25.726 KiB
total prune:         74 blobs / 1.072 MiB
remaining:           16 blobs / 38.003 KiB
unused size after prune: 0 B (0.00% of remaining size)

repacking packs
[0:00] 100.00%  2 / 2 packs repacked
rebuilding index
[0:00] 100.00%  3 / 3 packs processed
deleting obsolete index files
[0:00] 100.00%  3 / 3 files deleted
removing 3 old packs
[0:00] 100.00%  3 / 3 files deleted
done
```

## Removing snapshots according to a policy

Removing snapshots manually is tedious and error-prone, therefore restic allows specifying a policy (one or more `--keep-*` options) for which snapshots to keep. You can for example define how many hourly, daily, weekly, monthly and yearly snapshots to keep, and any other snapshots will be removed.

> [!WARNING]
> If you use an append-only repository with policy-based snapshot removal, some security considerations are important. Please refer to the section below for more information.

> [!NOTE]
> You can always use the `--dry-run` option of the `forget` command, which instructs restic to not remove anything but instead just print what actions would be performed.

The `forget` command accepts the following policy options:

- `--keep-last n` keep the `n` last (most recent) snapshots.
- `--keep-hourly n` for the last `n` hours which have one or more snapshots, keep only the most recent one for each hour.
- `--keep-daily n` for the last `n` days which have one or more snapshots, keep only the most recent one for each day.
- `--keep-weekly n` for the last `n` weeks which have one or more snapshots, keep only the most recent one for each week.
- `--keep-monthly n` for the last `n` months which have one or more snapshots, keep only the most recent one for each month.
- `--keep-yearly n` for the last `n` years which have one or more snapshots, keep only the most recent one for each year.
- `--keep-tag` keep snapshots that match at least one *tag list*. Each use of the option defines one list: tags separated by commas mean the snapshot must have all of those tags (AND within the list). When `--keep-tag` is given multiple times, the lists are combined with OR (the snapshot is kept if it matches any list). The `forget` command will exit with an error if all snapshots in a snapshot group would be removed as none of them satisfy the tag policy.
- `--keep-within duration` keep all snapshots having a timestamp within the specified duration of the latest snapshot, where `duration` is a number of years, months, days, and hours. E.g. `2y5m7d3h` will keep all snapshots made in the two years, five months, seven days and three hours before the latest (most recent) snapshot.
- `--keep-within-hourly duration` keep all hourly snapshots made within the specified duration of the latest snapshot. The `duration` is specified in the same way as for `--keep-within` and the method for determining hourly snapshots is the same as for `--keep-hourly`.
- `--keep-within-daily duration` keep all daily snapshots made within the specified duration of the latest snapshot.
- `--keep-within-weekly duration` keep all weekly snapshots made within the specified duration of the latest snapshot.
- `--keep-within-monthly duration` keep all monthly snapshots made within the specified duration of the latest snapshot.
- `--keep-within-yearly duration` keep all yearly snapshots made within the specified duration of the latest snapshot.

> [!NOTE]
> All calendar related options (`--keep-{hourly,daily,...}`) work on natural time boundaries and *not* relative to when you run `forget`. Weeks are Monday 00:00 to Sunday 23:59, days 00:00 to 23:59, hours :00 to :59, etc. They also only count hours/days/weeks/etc which have one or more snapshots. A value of `unlimited` will be interpreted as "forever", i.e. "keep all".

> [!NOTE]
> All duration related options (`--keep-{within-,}*`) ignore snapshots with a timestamp in the future (relative to when the `forget` command is run) and these snapshots will hence not be removed.

> [!NOTE]
> If there are not enough snapshots to keep one for each duration related `--keep-{within-,}*` option, the oldest snapshot is kept additionally and marked as `oldest` in the output (e.g. `oldest hourly snapshot`).

> [!NOTE]
> Specifying `--keep-tag ''` will match untagged snapshots only.

When `forget` is run with a policy, restic first loads the list of all snapshots and groups them by their host name and paths. The grouping options can be set with `--group-by`, e.g. using `--group-by paths,tags` to instead group snapshots by paths and tags. The policy is then applied to each group of snapshots individually. This is a safety feature to prevent accidental removal of unrelated backup sets. To disable grouping and apply the policy to all snapshots regardless of their host, paths and tags, use `--group-by ''` (that is, an empty value to `--group-by`). Note that one would normally set the `--group-by` option for the `backup` command to the same value.

Additionally, you can restrict the policy to only process snapshots which have a particular hostname with the `--host` parameter, or tags with the `--tag` option. Each `--tag` argument defines a tag list: tags separated by commas mean the snapshot must have all of those tags (AND within the list). When `--tag` is given multiple times, the lists are combined with OR (the snapshot is considered if it matches any list). For example, the following command removes all but the latest snapshot of all snapshots that have the tag `foo`:

```
$ restic forget --tag foo --keep-last 1
```

This command removes all but the last snapshot of all snapshots that have either the `foo` or `bar` tag set:

```
$ restic forget --tag foo --tag bar --keep-last 1
```

To only keep the last snapshot of all snapshots with both the tag `foo` and `bar` set use:

```
$ restic forget --tag foo,bar --keep-last 1
```

To ensure only untagged snapshots are considered, specify the empty string '' as the tag.

```
$ restic forget --tag '' --keep-last 1
```

For example, suppose you make one backup every day for 100 years. Then `forget --keep-daily 7 --keep-weekly 5 --keep-monthly 12 --keep-yearly 75` would keep the most recent 7 daily snapshots and 4 last-day-of-the-week ones (since the 7 dailies already include 1 weekly). Additionally, 12 or 11 last-day-of-the-month snapshots will be kept (depending on whether one of them ends up being the same as a daily or weekly). And finally 75 or 74 last-day-of-the-year snapshots are kept, depending on whether one of them ends up being the same as an already kept snapshot. All other snapshots are removed.

You might want to maintain the same policy as in the example above, but have irregular backups. For example, the 7 snapshots specified with `--keep-daily 7` might be spread over a longer period. If what you want is to keep daily snapshots for the last week, weekly for the last month, monthly for the last year and yearly for the last 75 years, you can instead specify `forget --keep-within-daily 7d --keep-within-weekly 1m --keep-within-monthly 1y --keep-within-yearly 75y` (note that `1w` is not a recognized duration, so you will have to specify `7d` instead).

The processed snapshots are evaluated against all `--keep-*` options but a snapshot only needs to match a single option to be kept (the results are ORed). This means that the most recent snapshot would match both hourly, daily and weekly `--keep-*` options, and possibly more depending on calendar.

Let's look at a simple example: Suppose you have made backups every weekday for the past two weeks, and on Fridays, you make an additional backup:

```
$ restic snapshots
repository f00c6e2a opened successfully
ID        Time                 Host        Tags        Paths
---------------------------------------------------------------
60e5c031  2025-04-21 11:00:00  mopped                  /home/user/work
1dccffe9  2025-04-22 11:00:00  mopped                  /home/user/work
90a5c949  2025-04-23 11:00:00  mopped                  /home/user/work
79580708  2025-04-24 11:00:00  mopped                  /home/user/work
8a603ddf  2025-04-25 11:00:00  mopped                  /home/user/work
ae33bf10  2025-04-25 23:00:00  mopped                  /home/user/work
fb8b1418  2025-04-28 11:00:00  mopped                  /home/user/work
1db188b4  2025-04-29 11:00:00  mopped                  /home/user/work
7baa4f28  2025-05-01 11:00:00  mopped                  /home/user/work
05c48af3  2025-05-02 11:00:00  mopped                  /home/user/work
ad72e262  2025-05-02 23:00:00  mopped                  /home/user/work
---------------------------------------------------------------
11 snapshots
```

However, for some reason, you missed making a backup last Wednesday. Then `forget --keep-daily 5` will keep only one snapshot per day for the last five days that had a snapshot and remove the other snapshots:

```
$ restic forget --keep-daily 5 --dry-run
repository f00c6e2a opened successfully
Applying Policy: keep 5 daily snapshots
keep 5 snapshots:
ID        Time                 Host        Tags        Reasons         Paths
-------------------------------------------------------------------------------
ae33bf10  2025-04-25 23:00:00  mopped                  daily snapshot  /home/user/work
fb8b1418  2025-04-28 11:00:00  mopped                  daily snapshot  /home/user/work
1db188b4  2025-04-29 11:00:00  mopped                  daily snapshot  /home/user/work
7baa4f28  2025-05-01 11:00:00  mopped                  daily snapshot  /home/user/work
ad72e262  2025-05-02 23:00:00  mopped                  daily snapshot  /home/user/work
-------------------------------------------------------------------------------
5 snapshots

remove 6 snapshots:
ID        Time                 Host        Tags        Paths
---------------------------------------------------------------
60e5c031  2025-04-21 11:00:00  mopped                  /home/user/work
1dccffe9  2025-04-22 11:00:00  mopped                  /home/user/work
90a5c949  2025-04-23 11:00:00  mopped                  /home/user/work
79580708  2025-04-24 11:00:00  mopped                  /home/user/work
8a603ddf  2025-04-25 11:00:00  mopped                  /home/user/work
05c48af3  2025-05-02 11:00:00  mopped                  /home/user/work
---------------------------------------------------------------
6 snapshots
```

As you can see, this kept a snapshot from the previous Friday since you missed the Wednesday backup. If you use `forget --keep-within-daily 7d` instead, you will only keep at most one daily backup from any given day for the last seven days. In this example, it means that no backups from the first week will be kept, regardless of how many backups exist in the second week:

```
$ restic forget --keep-within-daily 7d --dry-run
repository f00c6e2a opened successfully
Applying Policy: keep daily snapshots within 7d
keep 4 snapshots:
ID        Time                 Host        Tags        Reasons         Paths
-------------------------------------------------------------------------------
fb8b1418  2025-04-28 11:00:00  mopped                  daily within 7d  /home/user/work
1db188b4  2025-04-29 11:00:00  mopped                  daily within 7d  /home/user/work
7baa4f28  2025-05-01 11:00:00  mopped                  daily within 7d  /home/user/work
ad72e262  2025-05-02 23:00:00  mopped                  daily within 7d  /home/user/work
-------------------------------------------------------------------------------
4 snapshots

remove 7 snapshots:
ID        Time                 Host        Tags        Paths
---------------------------------------------------------------
60e5c031  2025-04-21 11:00:00  mopped                  /home/user/work
1dccffe9  2025-04-22 11:00:00  mopped                  /home/user/work
90a5c949  2025-04-23 11:00:00  mopped                  /home/user/work
79580708  2025-04-24 11:00:00  mopped                  /home/user/work
8a603ddf  2025-04-25 11:00:00  mopped                  /home/user/work
ae33bf10  2025-04-25 23:00:00  mopped                  /home/user/work
05c48af3  2025-05-02 11:00:00  mopped                  /home/user/work
---------------------------------------------------------------
7 snapshots
```

### Removing all snapshots

For safety reasons, restic refuses to act on an "empty" policy. For example, if one were to specify `--keep-last 0` to forget *all* snapshots in the repository, restic will respond that no snapshots will be removed. To delete all snapshots, use `--keep-last 1` and then finally remove the last snapshot manually (by passing the ID to `forget`).

Since restic 0.17.0, it is possible to delete all snapshots for a specific host, tag or path using the `--unsafe-allow-remove-all` option. The option must always be combined with a snapshot filter (by host, path or tag). For example the command `forget --tag example --unsafe-allow-remove-all` removes all snapshots with tag `example`.

### Security considerations in append-only mode

> [!NOTE]
> TL;DR: With append-only repositories, you should specifically use the `--keep-within` option of the `forget` command when removing snapshots.

To prevent a compromised backup client from deleting its backups (for example due to a ransomware infection), a repository service/backend can serve the repository in a so-called append-only mode. This means that the repository is served in such a way that it can only be written to and read from, while delete and overwrite operations are denied. Restic's [rest-server](https://github.com/restic/rest-server/) features an append-only mode, but few other standard backends do. To support append-only with such backends, you can use [rclone](https://rclone.org/commands/rclone_serve_restic/) as a complement in between the backup client and the backend service.

To remove snapshots and recover the corresponding disk space, the `forget` and `prune` commands require full read, write and delete access to the repository. If an attacker has this, the protection offered by append-only mode is naturally void. The usual and recommended setup with append-only repositories is therefore to use a separate and well-secured client whenever full access to the repository is needed, e.g. for administrative tasks such as running `forget`, `prune` and other maintenance commands.

However, even with append-only mode active and a separate, well-secured client used for administrative tasks, an attacker who is able to add garbage snapshots to the repository could bring the snapshot list into a state where all the legitimate snapshots risk being deleted by an unsuspecting administrator that runs the `forget` command with certain `--keep-*` options, leaving only the attacker's useless snapshots.

For example, if the `forget` policy is to keep three weekly snapshots, and the attacker adds an empty snapshot for each of the last three weeks, all with a timestamp (see the `backup` command's `--time` option) slightly more recent than the existing snapshots (but still within the target week), then the next time the repository administrator (or a scheduled job) runs the `forget` command with this policy, the legitimate snapshots will be removed (since the policy will keep only the most recent snapshot within each week). Even without running `prune`, recovering data would be messy and some metadata lost.

To avoid this, `forget` policies applied to append-only repositories should use the `--keep-within` option, as this will keep not only the attacker's snapshots but also the legitimate ones. Assuming the system time is correctly set when `forget` runs, this will allow the administrator to notice problems with the backup or the compromised host (e.g. by seeing more snapshots than usual or snapshots with suspicious timestamps). This is, of course, limited to the specified duration: if `forget --keep-within 7d` is run 8 days after the last good snapshot, then the attacker can still use that opportunity to remove all legitimate snapshots.

## Customizing pruning

To understand the custom options, this section first explains how the pruning process works:

1.  All snapshots and directories within snapshots are scanned to determine which data is still in use.

2.  For all files in the repository, restic finds out if the file is fully used, partly used or completely unused.

3.  Completely unused files are marked for deletion. Fully used files are kept. A partially used file is either kept or marked for repacking depending on user options.

    Note that for repacking, restic must download the file from the repository storage and re-upload the needed data in the repository. This can be very time-consuming for remote repositories.

4.  After deciding what to do, `prune` will actually perform the repack, modify the index according to the changes and delete the obsolete files.

The `prune` command accepts the following options:

- `--max-unused limit` allow unused data up to the specified limit within the repository. This allows restic to keep partly used files instead of repacking them.

  The limit can be specified in several ways:

  > - As an absolute size (e.g. `200M`). If you want to minimize the space used by your repository, pass `0` to this option.
  > - As a size relative to the total repository size (e.g. `10%`). This means that after prune, at most `10%` of the total data stored in the repository may be unused data. If the repository after prune has a size of 500MB, then at most 50MB may be unused.
  > - If the string `unlimited` is passed, there is no limit for partly unused files. This means that as long as some data is still used within a file stored in the repo, restic will just leave it there. Use this if you want to minimize the time and bandwidth used by the `prune` operation. Note that metadata will still be repacked.

  Restic tries to repack as little data as possible while still ensuring this limit for unused data. The default value is 5%.

- `--max-repack-size size` if set limits the total size of files to repack. As `prune` first stores all repacked files and deletes the obsolete files at the end, this option might be handy if you expect many files to be repacked and fear to run low on storage.

- `--repack-cacheable-only` if set to true only files which contain metadata and would be stored in the cache are repacked. Other pack files are not repacked if this option is set. This allows a very fast repacking using only cached data. It can, however, imply that the unused data in your repository exceeds the value given by `--max-unused`. The default value is false.

- `--repack-smaller-than` will repack all packfiles below the size of `--repack-smaller-than`. This allows repacking packfiles that initially came from a repository with a smaller `--pack-size` to be compacted into larger packfiles.

- `--dry-run` only show what `prune` would do.

- `--verbose` increased verbosity shows additional statistics for `prune`.

- `--json` gives the statistics in JSON format.

## Recovering from "no free space" errors

In some cases when a repository has grown large enough to fill up all disk space or the allocated quota, then `prune` might fail to free space. `prune` works in such a way that a repository remains usable no matter at which point the command is interrupted. However, this also means that `prune` requires some scratch space to work.

In most cases it is sufficient to instruct `prune` to use as little scratch space as possible by running it as `prune --max-repack-size 0`. Note that for restic versions before 0.13.0 `prune --max-repack-size 1` must be used. Obviously, this can only work if several snapshots have been removed using `forget` before. This then allows the `prune` command to actually remove data from the repository. If the command succeeds, but there is still little free space, then remove a few more snapshots and run `prune` again.

If `prune` fails to complete, then `prune --unsafe-recover-no-free-space SOME-ID` is available as a method of last resort. It allows prune to work with little to no free space. However, a **failed** `prune` run can cause the repository to become **temporarily unusable**. Therefore, make sure that you have a stable connection to the repository storage, before running this command. In case the command fails, it may become necessary to manually remove all files from the `index/` folder of the repository and run `restic repair index` afterwards.

To prevent accidental usages of the `--unsafe-recover-no-free-space` option it is necessary to first run `prune --unsafe-recover-no-free-space SOME-ID` and then replace `SOME-ID` with the requested ID.

---

<!-- source: restic/070_encryption.rst -->

# Encryption

*"The design might not be perfect, but it’s good. Encryption is a first-class feature, the implementation looks sane and I guess the deduplication trade-off is worth it. So… I’m going to use restic for my personal backups.*" [Filippo Valsorda](https://words.filippo.io/restic-cryptography/)

## Managing repository keys

The `key` command allows you to set multiple access keys or passwords per repository. In fact, you can use the `list`, `add`, `remove`, and `passwd` (changes a password) sub-commands to manage these keys very precisely:

```
$ restic -r /srv/restic-repo key list
enter password for repository:
 ID          User        Host        Created
----------------------------------------------------------------------
*eb78040b    username    kasimir   2015-08-12 13:29:57

$ restic -r /srv/restic-repo key add
enter password for repository:
enter password for new key:
enter password again:
saved new key as <Key of username@kasimir, created on 2015-08-12 13:35:05.316831933 +0200 CEST>

$ restic -r /srv/restic-repo key list
enter password for repository:
 ID          User        Host        Created
----------------------------------------------------------------------
 5c657874    username    kasimir   2015-08-12 13:35:05
*eb78040b    username    kasimir   2015-08-12 13:29:57
```

Note that the currently used key is indicated by an asterisk (`*`).

---

<!-- source: restic/075_scripting.rst -->

# Scripting

This section covers environment variables and how certain tasks may be accomplished when you use restic via scripts.

## Environment variables

In addition to command-line options, restic supports passing various options in environment variables, which are listed below. Explicit command-line options override the corresponding environment variables. For example, `-r` (or `--repo`) overrides `RESTIC_REPOSITORY`.

```
RESTIC_REPOSITORY_FILE              Name of file containing the repository location (overridden by --repository-file)
RESTIC_REPOSITORY                   Location of repository (overridden by -r)
RESTIC_PASSWORD_FILE                Location of password file (overridden by --password-file)
RESTIC_PASSWORD                     The actual password for the repository
RESTIC_PASSWORD_COMMAND             Command printing the password for the repository to stdout
RESTIC_KEY_HINT                     ID of key to try decrypting first, before other keys
RESTIC_CACERT                       Location(s) of certificate file(s), comma separated if multiple (overridden by --cacert)
RESTIC_TLS_CLIENT_CERT              Location of TLS client certificate and private key (overridden by --tls-client-cert)
RESTIC_HTTP_USER_AGENT              HTTP user agent for outgoing HTTP requests (overridden by --http-user-agent)
RESTIC_CACHE_DIR                    Location of the cache directory
RESTIC_COMPRESSION                  Compression mode (only available for repository format version 2)
RESTIC_HOST                         Only consider snapshots for this host / Set the hostname for the snapshot manually (overridden by --host)
RESTIC_PROGRESS_FPS                 Frames per second by which the progress bar is updated
RESTIC_PACK_SIZE                    Target size for pack files
RESTIC_READ_CONCURRENCY             Concurrency for file reads
RESTIC_IGNORE_CTIME                 Ignore ctime changes when comparing files (overridden by --ignore-ctime)
RESTIC_IGNORE_INODE                 Ignore inode changes when comparing files (overridden by --ignore-inode)

RESTIC_FROM_REPOSITORY              Source repository for copy (overridden by --from-repo)
RESTIC_FROM_REPOSITORY_FILE         File containing source repository for copy (overridden by --from-repository-file)
RESTIC_FROM_PASSWORD                Password for the source repository (copy)
RESTIC_FROM_PASSWORD_FILE           Password file for the source repository (overridden by --from-password-file)
RESTIC_FROM_PASSWORD_COMMAND        Command to obtain source repository password (overridden by --from-password-command)
RESTIC_FROM_KEY_HINT                Key ID to try first when opening the source repository (overridden by --from-key-hint)

TMPDIR                              Location for temporary files (except Windows)
TMP                                 Location for temporary files (only Windows)

AWS_ACCESS_KEY_ID                   Amazon S3 access key ID
AWS_SECRET_ACCESS_KEY               Amazon S3 secret access key
AWS_SESSION_TOKEN                   Amazon S3 temporary session token
AWS_DEFAULT_REGION                  Amazon S3 default region
AWS_PROFILE                         Amazon credentials profile (alternative to specifying key and region)
AWS_SHARED_CREDENTIALS_FILE         Location of the AWS CLI shared credentials file (default: ~/.aws/credentials)
RESTIC_AWS_ASSUME_ROLE_ARN          Amazon IAM Role ARN to assume using discovered credentials
RESTIC_AWS_ASSUME_ROLE_SESSION_NAME Session Name to use with the role assumption
RESTIC_AWS_ASSUME_ROLE_EXTERNAL_ID  External ID to use with the role assumption
RESTIC_AWS_ASSUME_ROLE_POLICY       Inline Amazon IAM session policy
RESTIC_AWS_ASSUME_ROLE_REGION       Region to use for IAM calls for the role assumption (default: us-east-1)
RESTIC_AWS_ASSUME_ROLE_STS_ENDPOINT URL to the STS endpoint (default is determined based on RESTIC_AWS_ASSUME_ROLE_REGION). You generally do not need to set this, advanced use only.

AZURE_ACCOUNT_NAME                  Account name for Azure
AZURE_ACCOUNT_KEY                   Account key for Azure
AZURE_ACCOUNT_SAS                   Shared access signatures (SAS) for Azure
AZURE_ENDPOINT_SUFFIX               Endpoint suffix for Azure Storage (default: core.windows.net)
AZURE_FORCE_CLI_CREDENTIAL          Force the use of Azure CLI credentials for authentication

B2_ACCOUNT_ID                       Account ID or applicationKeyId for Backblaze B2
B2_ACCOUNT_KEY                      Account Key or applicationKey for Backblaze B2

GOOGLE_PROJECT_ID                   Project ID for Google Cloud Storage
GOOGLE_APPLICATION_CREDENTIALS      Application Credentials for Google Cloud Storage (e.g. $HOME/.config/gs-secret-restic-key.json)
GOOGLE_ACCESS_TOKEN                 Bearer access token for Google Cloud Storage (alternative to default application credentials)

OS_AUTH_URL                         Auth URL for keystone authentication
OS_REGION_NAME                      Region name for keystone authentication
OS_USERNAME                         Username for keystone authentication
OS_USER_ID                          User ID for keystone v3 authentication
OS_PASSWORD                         Password for keystone authentication
OS_TENANT_ID                        Tenant ID for keystone v2 authentication
OS_TENANT_NAME                      Tenant name for keystone v2 authentication

OS_USER_DOMAIN_NAME                 User domain name for keystone authentication
OS_USER_DOMAIN_ID                   User domain ID for keystone v3 authentication
OS_PROJECT_NAME                     Project name for keystone authentication
OS_PROJECT_DOMAIN_NAME              Project domain name for keystone authentication
OS_PROJECT_DOMAIN_ID                Project domain ID for keystone v3 authentication
OS_TRUST_ID                         Trust ID for keystone v3 authentication

OS_APPLICATION_CREDENTIAL_ID        Application Credential ID (keystone v3)
OS_APPLICATION_CREDENTIAL_NAME      Application Credential Name (keystone v3)
OS_APPLICATION_CREDENTIAL_SECRET    Application Credential Secret (keystone v3)

OS_STORAGE_URL                      Storage URL for token authentication
OS_AUTH_TOKEN                       Auth token for token authentication

RCLONE_BWLIMIT                      rclone bandwidth limit

RESTIC_REST_USERNAME                Restic REST Server username
RESTIC_REST_PASSWORD                Restic REST Server password

ST_AUTH                             Auth URL for keystone v1 authentication
ST_USER                             Username for keystone v1 authentication
ST_KEY                              Password for keystone v1 authentication
```

See `caching` for the rules concerning cache locations when `RESTIC_CACHE_DIR` is not set.

The external programs that restic may execute include `rclone` (for rclone backends) and `ssh` (for the SFTP backend). These may respond to further environment variables and configuration files; see their respective manuals.

## Checking if a repository is already initialized

You may find a need to check if a repository is already initialized, perhaps to prevent your script from trying to initialize a repository multiple times (the `init` command contains a check to prevent overwriting existing repositories). The command `cat config` may be used for this purpose:

```
$ restic -r /srv/restic-repo cat config
Fatal: repository does not exist: unable to open config file: stat /srv/restic-repo/config: no such file or directory
Is there a repository at the following location?
/srv/restic-repo
```

If a repository does not exist, restic (since 0.17.0) will return exit code `10` and print a corresponding error message. Older versions return exit code `1`. Note that restic will also return exit code `1` if a different error is encountered (e.g.: incorrect password to `cat config`) and it may print a different error message. If there are no errors, restic will return a zero exit code and print the repository metadata.

## Exit codes

Restic commands return an exit code that signals whether the command was successful. The following table provides a general description, see the help of each command for a more specific description.

> [!WARNING]
> New exit codes will be added over time. If an unknown exit code is returned, then it MUST be treated as a command failure.

|  |  |
|----|----|
| 0 | Command was successful |
| 1 | Command failed, see command help for more details |
| 2 | Go runtime error |
| 3 | `backup` could not read some source data, or `forget` could not remove one or more snapshots |
| 10 | Repository does not exist (since restic 0.17.0) |
| 11 | Failed to lock repository (since restic 0.17.0) |
| 12 | Wrong password (since restic 0.17.1) |
| 130 | Command was cancelled (e.g. SIGINT or SIGTERM) |

## JSON output

Restic outputs JSON data to `stdout` if requested with the `--json` flag. The structure of that data varies depending on the circumstance. The JSON output of most restic commands is documented here.

> [!NOTE]
> Not all commands support JSON output. If a command does not support JSON output, feel free to submit a pull request!

> [!WARNING]
> The JSON output is intended to remain backwards compatible. However, new message types or fields may be added at any time. Similarly, enum-like fields for which a fixed list of allowed values is documented may be extended at any time.

### Exit errors

Fatal errors will result in a final JSON message on `stderr` before the process exits. It will hold the error message and the exit code.

> [!NOTE]
> Some errors cannot be caught and reported this way, such as Go runtime errors or command line parsing errors.

|                |                             |        |
|----------------|-----------------------------|--------|
| `message_type` | Always "exit_error"         | string |
| `code`         | Exit code (see above chart) | int    |
| `message`      | Error message               | string |

### Output formats

Commands print their main JSON output on `stdout`. The generated JSON output uses one of the following two formats.

> [!NOTE]
> Not all messages and errors have been converted to JSON yet. Feel free to submit a pull request!

The datatypes specified in the following sections roughly correspond to the underlying Go types and are mapped to the JSON types as follows:

- `int32`, `int64`, `uint32`, `uint64` and `float64` are encoded as number.
- `bool` and `string` correspond to the respective types.
- `[]` in front of a type indicates that the field is an array of the respective type.
- `time.Time` is encoded as a string in RFC3339 format.
- `os.FileMode` is encoded as an `uint32`.

If a field contains a default value like `0` or `""`, it may be omitted from the JSON output.

#### Single JSON document

Several commands output a single JSON document that can be parsed in its entirety. Depending on the command, the output consists of either a single or multiple lines.

#### JSON lines

Several commands, in particular long running ones or those that generate a large output, use a format also known as JSON lines. It consists of a stream of new-line separated JSON messages. You can determine the nature of the message using the `message_type` field.

Messages with type `status` are emitted at a regular interval while the command runs, by default about ten times per second, regardless of whether the output is a terminal or a pipe. Passing `--quiet` disables them. The `RESTIC_PROGRESS_FPS` environment variable overrides both: it sets the number of status updates per second and re-enables them even when `--quiet` is set. Values below 1 are allowed, for example `0.0166` results in roughly one status message per minute, which is useful when capturing logs.

### backup

The `backup` command uses the JSON lines format with the following message types.

#### Status

|  |  |  |
|----|----|----|
| `message_type` | Always "status" | string |
| `seconds_elapsed` | Time since backup started | uint64 |
| `seconds_remaining` | Estimated time remaining | uint64 |
| `percent_done` | Fraction of data backed up (bytes_done/total_bytes) | float64 |
| `total_files` | Total number of files detected | uint64 |
| `files_done` | Files completed (backed up to repo) | uint64 |
| `total_bytes` | Total number of bytes in backup set | uint64 |
| `bytes_done` | Number of bytes completed (backed up to repo) | uint64 |
| `error_count` | Number of errors | uint64 |
| `current_files` | List of files currently being backed up | \[\]string |

#### Error

These errors are printed on `stderr`.

|                 |                                           |        |
|-----------------|-------------------------------------------|--------|
| `message_type`  | Always "error"                            | string |
| `error.message` | Error message                             | string |
| `during`        | What restic was trying to do              | string |
| `item`          | Usually, the path of the problematic file | string |

#### Verbose status

Verbose status provides details about the progress, including details about backed up files.

|  |  |  |
|----|----|----|
| `message_type` | Always "verbose_status" | string |
| `action` | Either "new", "unchanged", "modified" or "scan_finished" | string |
| `item` | The item in question | string |
| `duration` | How long it took, in seconds | float64 |
| `data_size` | How big the item is | uint64 |
| `data_size_in_repo` | How big the item is in the repository | uint64 |
| `metadata_size` | How big the metadata is | uint64 |
| `metadata_size_in_repo` | How big the metadata is in the repository | uint64 |
| `total_files` | Total number of files | uint64 |

Excluded backup items are detailed in this format:

|                |                        |        |
|----------------|------------------------|--------|
| `message_type` | Always "excluded_item" | string |
| `item`         | The item in question   | string |

#### Summary

Summary is the last output line in a successful backup.

|  |  |  |
|----|----|----|
| `message_type` | Always "summary" | string |
| `dry_run` | Whether the backup was a dry run | bool |
| `files_new` | Number of new files | uint64 |
| `files_changed` | Number of files that changed | uint64 |
| `files_unmodified` | Number of files that did not change | uint64 |
| `dirs_new` | Number of new directories | uint64 |
| `dirs_changed` | Number of directories that changed | uint64 |
| `dirs_unmodified` | Number of directories that did not change | uint64 |
| `data_blobs` | Number of data blobs added | int64 |
| `tree_blobs` | Number of tree blobs added | int64 |
| `data_added` | Amount of (uncompressed) data added, in bytes | uint64 |
| `data_added_packed` | Amount of data added (after compression), in bytes | uint64 |
| `total_files_processed` | Total number of files processed | uint64 |
| `total_bytes_processed` | Total number of bytes processed | uint64 |
| `backup_start` | Time at which the backup was started | time.Time |
| `backup_end` | Time at which the backup was completed | time.Time |
| `total_duration` | Total time it took for the operation to complete | float64 |
| `snapshot_id` | ID of the new snapshot. Field is omitted if snapshot creation was skipped | string |

### cat

The `cat` command is used to inspect and print internal repository objects to stdout. This is primarily useful for debugging, understanding repository structure, or recovering data from a damaged repository. For details refer to the `view-repository-objects` section.

### check

The `check` command uses the JSON lines format with the following message types. Error lines are JSON objects on stderr; when the command finishes, one JSON summary is printed on stdout.

#### Summary

|  |  |  |
|----|----|----|
| `message_type` | Always "summary" | string |
| `num_errors` | Number of errors | int64 |
| `broken_packs` | Run "restic repair packs ID..." and "restic repair snapshots --forget" to remove damaged files | \[\]string |
| `suggest_repair_index` | Run "restic repair index" | bool |
| `suggest_prune` | Run "restic prune" | bool |

#### Error

These errors are printed on `stderr`.

|  |  |  |
|----|----|----|
| `message_type` | Always "error" | string |
| `message` | Error message. May change in arbitrary ways across restic versions. | string |

### diff

The `diff` command uses the JSON lines format with the following message types.

#### change

|  |  |  |
|----|----|----|
| `message_type` | Always "change" | string |
| `path` | Path that has changed | string |
| `modifier` | Type of change, a concatenation of the following characters: "+" = added, "-" = removed, "T" = entry type changed, "M" = file content changed, "U" = metadata changed, "?" = bitrot detected | string |

#### statistics

|  |  |  |
|----|----|----|
| `message_type` | Always "statistics" | string |
| `source_snapshot` | ID of first snapshot | string |
| `target_snapshot` | ID of second snapshot | string |
| `changed_files` | Number of changed files | int64 |
| `added` | Added items | [DiffStat object](#DiffStat object) |
| `removed` | Removed items | [DiffStat object](#DiffStat object) |

<div id="DiffStat object">

DiffStat object

</div>

|              |                                           |        |
|--------------|-------------------------------------------|--------|
| `files`      | Number of changed files                   | int64  |
| `dirs`       | Number of changed directories             | int64  |
| `others`     | Number of changed other directory entries | int64  |
| `data_blobs` | Number of data blobs                      | int64  |
| `tree_blobs` | Number of tree blobs                      | int64  |
| `bytes`      | Number of bytes                           | uint64 |

### find

The `find` command outputs a single JSON document containing an array of JSON objects with matches for your search term. These matches are organized by snapshot.

If the `--blob`, `--tree` or `--pack` option is passed, then the output is an array of [Blob objects](#Blob objects).

|  |  |  |
|----|----|----|
| `hits` | Number of matches in the snapshot | uint64 |
| `snapshot` | ID of the snapshot | string |
| `matches` | Details of a match | \[\] [Match object](#Match object) |

<div id="Match object">

Match object

</div>

|               |                                            |             |
|---------------|--------------------------------------------|-------------|
| `path`        | Object path                                | string      |
| `permissions` | UNIX permissions                           | string      |
| `name`        | Object name                                | string      |
| `type`        | Object type e.g. file, dir, etc...         | string      |
| `atime`       | Access time                                | time.Time   |
| `mtime`       | Modification time                          | time.Time   |
| `ctime`       | Change time                                | time.Time   |
| `user`        | Name of owner                              | string      |
| `group`       | Name of group                              | string      |
| `inode`       | Inode number                               | uint64      |
| `mode`        | UNIX file mode, shorthand of `permissions` | os.FileMode |
| `device_id`   | OS specific device identifier              | uint64      |
| `links`       | Number of hardlinks                        | uint64      |
| `linktarget`  | Target of a symlink                        | string      |
| `uid`         | ID of owner                                | uint32      |
| `gid`         | ID of group                                | uint32      |
| `size`        | Size of object in bytes                    | uint64      |

<div id="Blob objects">

Blob objects

</div>

|               |                                            |           |
|---------------|--------------------------------------------|-----------|
| `object_type` | Either "blob" or "tree"                    | string    |
| `id`          | ID of found blob                           | string    |
| `path`        | Path in snapshot                           | string    |
| `parent_tree` | Parent tree blob, only set for type "blob" | string    |
| `snapshot`    | Snapshot ID                                | string    |
| `time`        | Snapshot timestamp                         | time.Time |

### forget

The `forget` command prints a single JSON document containing an array of ForgetGroups. If specific snapshot IDs are specified, then no output is generated.

When using the `--prune` option, its output is appended in the JSON lines format.

#### ForgetGroup

|  |  |  |
|----|----|----|
| `tags` | Tags identifying the snapshot group | \[\]string |
| `host` | Host identifying the snapshot group | string |
| `paths` | Paths identifying the snapshot group | \[\]string |
| `keep` | Array of Snapshot that are kept | \[\] [Snapshot object](#Snapshot object) |
| `remove` | Array of Snapshot that were removed | \[\] [Snapshot object](#Snapshot object) |
| `reasons` | Array of KeepReason objects describing why a snapshot is kept | \[\] [KeepReason object](#KeepReason object) |

<div id="Snapshot object">

Snapshot object

</div>

|  |  |  |
|----|----|----|
| `time` | Timestamp of when the backup was started | time.Time |
| `parent` | ID of the parent snapshot | string |
| `tree` | ID of the root tree blob | string |
| `paths` | List of paths included in the backup | \[\]string |
| `hostname` | Hostname of the backed up machine | string |
| `username` | Username the backup command was run as | string |
| `uid` | ID of owner | uint32 |
| `gid` | ID of group | uint32 |
| `excludes` | List of paths and globs excluded from the backup | \[\]string |
| `tags` | List of tags for the snapshot in question | \[\]string |
| `program_version` | restic version used to create snapshot | string |
| `summary` | Snapshot statistics | [SnapshotSummary object](#SnapshotSummary object) |
| `id` | Snapshot ID | string |
| `short_id` | Snapshot ID, short form (deprecated) | string |

<div id="KeepReason object">

KeepReason object

</div>

|  |  |  |
|----|----|----|
| `snapshot` | Snapshot described by this object | [Snapshot object](#Snapshot object) |
| `matches` | Array containing descriptions of the matching criteria | \[\]string |

### prune

The `prune` command uses the JSON lines format, but only outputs a single message.

|  |  |  |
|----|----|----|
| `message_type` | Always "summary" | string |
| `blobs` | Statistics regarding data blobs | [PruneBlobs object](#PruneBlobs object) |
| `bytes` | Statistics regarding sizes in bytes | [PruneSizes object](#PruneSizes object) |
| `packfiles` | Statistics regarding packfiles | [PrunePackfiles object](#PrunePackfiles object) |

<div id="PruneBlobs object">

PruneBlobs object

</div>

<table style="width:92%;">
<colgroup>
<col style="width: 25%" />
<col style="width: 56%" />
<col style="width: 9%" />
</colgroup>
<tbody>
<tr>
<td><code>used</code></td>
<td>Number of used blobs</td>
<td>uint</td>
</tr>
<tr>
<td><code>duplicate</code></td>
<td>Number of duplicate blobs</td>
<td>uint</td>
</tr>
<tr>
<td><code>unused</code></td>
<td>Number of unused blobs</td>
<td>uint</td>
</tr>
<tr>
<td><code>total</code></td>
<td>Total number of blobs</td>
<td>uint</td>
</tr>
<tr>
<td><code>repack</code></td>
<td>Number of blobs to be repacked</td>
<td>uint</td>
</tr>
<tr>
<td colspan="2"><code>repack_remove</code> | Number of blobs removed by repacking</td>
<td>uint</td>
</tr>
<tr>
<td colspan="2"><code>remove</code> | Number of blobs removed by pack deletion</td>
<td>uint</td>
</tr>
<tr>
<td colspan="2"><code>remove_total</code> | Total number of blobs to be removed</td>
<td>uint</td>
</tr>
<tr>
<td><code>remaining</code></td>
<td>Number of blobs remaining</td>
<td>uint</td>
</tr>
</tbody>
</table>

<div id="PruneSizes object">

PruneSizes object

</div>

<table style="width:94%;">
<colgroup>
<col style="width: 29%" />
<col style="width: 52%" />
<col style="width: 12%" />
</colgroup>
<tbody>
<tr>
<td><code>used</code></td>
<td>Size of used blobs</td>
<td>uint64</td>
</tr>
<tr>
<td><code>duplicate</code></td>
<td>Size of duplicate blobs</td>
<td>uint64</td>
</tr>
<tr>
<td><code>unused</code></td>
<td>Size of unused blobs</td>
<td>uint64</td>
</tr>
<tr>
<td><code>unreferenced</code></td>
<td>Size of unreferenced pack files</td>
<td>uint64</td>
</tr>
<tr>
<td><code>uncompressed</code></td>
<td>Size of uncompressed pack files</td>
<td>uint64</td>
</tr>
<tr>
<td><code>total</code></td>
<td>Total size of blobs</td>
<td>uint64</td>
</tr>
<tr>
<td><code>repack</code></td>
<td>Size of blobs to be repacked</td>
<td>uint64</td>
</tr>
<tr>
<td><code>repack_remove</code></td>
<td>Size of blobs removed by repacking</td>
<td>uint64</td>
</tr>
<tr>
<td colspan="2"><code>remove</code> | Size of blobs removed by pack deletion</td>
<td>uint64</td>
</tr>
<tr>
<td><code>remove_total</code></td>
<td>Total size of blobs to be removed</td>
<td>uint64</td>
</tr>
<tr>
<td><code>remaining</code></td>
<td>Size of blobs remaining</td>
<td>uint64</td>
</tr>
<tr>
<td colspan="2"><code>remaining_unused</code> | Size of remaining unused blobs</td>
<td>uint64</td>
</tr>
</tbody>
</table>

<div id="PrunePackfiles object">

PrunePackfiles object

</div>

|                |                                      |      |
|----------------|--------------------------------------|------|
| `used`         | Number of used pack files            | uint |
| `unused`       | Number of unused pack files          | uint |
| `partly_used`  | Number of partially used pack files  | uint |
| `unreferenced` | Number of unreferenced pack files    | uint |
| `total`        | Total number of pack files           | uint |
| `keep`         | Number of pack files to keep         | uint |
| `repack`       | Number of pack files to repack       | uint |
| `remove`       | Number of pack files to remove       | uint |
| `remove_total` | Total number of pack files to remove | uint |

### init

The `init` command uses the JSON lines format, but only outputs a single message.

|                |                              |        |
|----------------|------------------------------|--------|
| `message_type` | Always "initialized"         | string |
| `id`           | ID of the created repository | string |
| `repository`   | URL of the repository        | string |

### key list

The `key list` command returns an array of objects with the following structure.

|            |                                   |                 |
|------------|-----------------------------------|-----------------|
| `current`  | Is currently used key?            | bool            |
| `id`       | Unique key ID                     | string          |
| `userName` | User who created it               | string          |
| `hostName` | Name of machine it was created on | string          |
| `created`  | Timestamp when it was created     | local time.Time |

### ls

The `ls` command uses the JSON lines format with the following message types. As an exception, the `struct_type` field is used to determine the message type.

#### snapshot

|  |  |  |
|----|----|----|
| `message_type` | Always "snapshot" | string |
| `struct_type` | Always "snapshot" (deprecated) | string |
| `time` | Timestamp of when the backup was started | time.Time |
| `parent` | ID of the parent snapshot | string |
| `tree` | ID of the root tree blob | string |
| `paths` | List of paths included in the backup | \[\]string |
| `hostname` | Hostname of the backed up machine | string |
| `username` | Username the backup command was run as | string |
| `uid` | ID of owner | uint32 |
| `gid` | ID of group | uint32 |
| `excludes` | List of paths and globs excluded from the backup | \[\]string |
| `tags` | List of tags for the snapshot in question | \[\]string |
| `program_version` | restic version used to create snapshot | string |
| `summary` | Snapshot statistics | [SnapshotSummary object](#SnapshotSummary object) |
| `id` | Snapshot ID | string |
| `short_id` | Snapshot ID, short form (deprecated) | string |

#### node

|                |                            |             |
|----------------|----------------------------|-------------|
| `message_type` | Always "node"              | string      |
| `struct_type`  | Always "node" (deprecated) | string      |
| `name`         | Node name                  | string      |
| `type`         | Node type                  | string      |
| `path`         | Node path                  | string      |
| `uid`          | UID of node                | uint32      |
| `gid`          | GID of node                | uint32      |
| `size`         | Size in bytes              | uint64      |
| `mode`         | Node mode                  | os.FileMode |
| `permissions`  | Node mode as string        | string      |
| `atime`        | Node access time           | time.Time   |
| `mtime`        | Node modification time     | time.Time   |
| `ctime`        | Node change time (ctime)   | time.Time   |
| `inode`        | Inode number of node       | uint64      |

### restore

The `restore` command uses the JSON lines format with the following message types.

#### Status

|  |  |  |
|----|----|----|
| `message_type` | Always "status" | string |
| `seconds_elapsed` | Time since restore started | uint64 |
| `percent_done` | Percentage of data restored (bytes_restored/total_bytes) | float64 |
| `total_files` | Total number of files detected | uint64 |
| `files_restored` | Files restored | uint64 |
| `files_skipped` | Files skipped due to overwrite setting | uint64 |
| `files_deleted` | Files deleted | uint64 |
| `total_bytes` | Total number of bytes in restore set | uint64 |
| `bytes_restored` | Number of bytes restored | uint64 |
| `bytes_skipped` | Total size of skipped files | uint64 |

#### Error

These errors are printed on `stderr`.

|                 |                                           |        |
|-----------------|-------------------------------------------|--------|
| `message_type`  | Always "error"                            | string |
| `error.message` | Error message                             | string |
| `during`        | Always "restore"                          | string |
| `item`          | Usually, the path of the problematic file | string |

#### Verbose status

Verbose status provides details about the progress, including details about restored files. Only printed if `--verbose=2` is specified.

|  |  |  |
|----|----|----|
| `message_type` | Always "verbose_status" | string |
| `action` | Either "restored", "updated", "unchanged" or "deleted" | string |
| `item` | The item in question | string |
| `size` | Size of the item in bytes | uint64 |

#### Summary

|                   |                                        |        |
|-------------------|----------------------------------------|--------|
| `message_type`    | Always "summary"                       | string |
| `seconds_elapsed` | Time since restore started             | uint64 |
| `total_files`     | Total number of files detected         | uint64 |
| `files_restored`  | Files restored                         | uint64 |
| `files_skipped`   | Files skipped due to overwrite setting | uint64 |
| `files_deleted`   | Files deleted                          | uint64 |
| `total_bytes`     | Total number of bytes in restore set   | uint64 |
| `bytes_restored`  | Number of bytes restored               | uint64 |
| `bytes_skipped`   | Total size of skipped files            | uint64 |

### snapshots

The snapshots command returns a single JSON array with objects of the structure outlined below.

|  |  |  |
|----|----|----|
| `time` | Timestamp of when the backup was started | time.Time |
| `parent` | ID of the parent snapshot | string |
| `tree` | ID of the root tree blob | string |
| `paths` | List of paths included in the backup | \[\]string |
| `hostname` | Hostname of the backed up machine | string |
| `username` | Username the backup command was run as | string |
| `uid` | ID of owner | uint32 |
| `gid` | ID of group | uint32 |
| `excludes` | List of paths and globs excluded from the backup | \[\]string |
| `tags` | List of tags for the snapshot in question | \[\]string |
| `program_version` | restic version used to create snapshot | string |
| `summary` | Snapshot statistics | [SnapshotSummary object](#SnapshotSummary object) |
| `id` | Snapshot ID | string |
| `short_id` | Snapshot ID, short form (deprecated) | string |

<div id="SnapshotSummary object">

SnapshotSummary object

</div>

The contained statistics reflect the information at the point in time when the snapshot was created.

|  |  |  |
|----|----|----|
| `backup_start` | Time at which the backup was started | time.Time |
| `backup_end` | Time at which the backup was completed | time.Time |
| `files_new` | Number of new files | uint64 |
| `files_changed` | Number of files that changed | uint64 |
| `files_unmodified` | Number of files that did not change | uint64 |
| `dirs_new` | Number of new directories | uint64 |
| `dirs_changed` | Number of directories that changed | uint64 |
| `dirs_unmodified` | Number of directories that did not change | uint64 |
| `data_blobs` | Number of data blobs added | int64 |
| `tree_blobs` | Number of tree blobs added | int64 |
| `data_added` | Amount of (uncompressed) data added, in bytes | uint64 |
| `data_added_packed` | Amount of data added (after compression), in bytes | uint64 |
| `total_files_processed` | Total number of files processed | uint64 |
| `total_bytes_processed` | Total number of bytes processed | uint64 |

### stats

The stats command returns a single JSON object.

|  |  |  |
|----|----|----|
| `total_size` | Repository size in bytes | uint64 |
| `total_file_count` | Number of files backed up in the repository | uint64 |
| `total_blob_count` | Number of blobs in the repository | uint64 |
| `snapshots_count` | Number of processed snapshots | uint64 |
| `total_uncompressed_size` | Repository size in bytes if blobs were uncompressed | uint64 |
| `compression_ratio` | Factor by which the already compressed data has shrunk due to compression | float64 |
| `compression_progress` | Percentage of already compressed data | float64 |
| `compression_space_saving` | Overall space saving due to compression | float64 |

### tag

The `tag` command uses the JSON lines format with the following message types.

#### Changed

|                   |                                      |        |
|-------------------|--------------------------------------|--------|
| `message_type`    | Always "changed"                     | string |
| `old_snapshot_id` | ID of the snapshot before the change | string |
| `new_snapshot_id` | ID of the snapshot after the change  | string |

#### Summary

|                     |                                   |        |
|---------------------|-----------------------------------|--------|
| `message_type`      | Always "summary"                  | string |
| `changed_snapshots` | Total number of changed snapshots | int64  |

### version

The version command returns a single JSON object.

|                |                    |        |
|----------------|--------------------|--------|
| `message_type` | Always "version"   | string |
| `version`      | restic version     | string |
| `go_version`   | Go compile version | string |
| `go_os`        | Go OS              | string |
| `go_arch`      | Go architecture    | string |

---

<!-- source: restic/REST_backend.rst -->

# REST Backend

Restic can interact with an HTTP backend that respects the following REST API.

The following values are valid for `{type}`:

- `data`
- `keys`
- `locks`
- `snapshots`
- `index`
- `config`

The API version is selected via the `Accept` HTTP header in the request. The following values are defined:

- `application/vnd.x.restic.rest.v1` or empty: Select API version 1
- `application/vnd.x.restic.rest.v2`: Select API version 2

The server will respond with the value of the highest version it supports in the `Content-Type` HTTP response header for the HTTP requests which should return JSON. Any different value for this header means API version 1.

The placeholder `{path}` in this document is a path to the repository, so that multiple different repositories can be accessed. The default path is `/`. The path must end with a slash.

## POST {path}?create=true

This request is used to initially create a new repository. The server responds with "200 OK" if the repository structure was created successfully or already exists, otherwise an error is returned.

## DELETE {path}

Deletes the repository on the server side. The server responds with "200 OK" if the repository was successfully removed. If this function is not implemented the server returns "501 Not Implemented", if this is denied by the server it returns "403 Forbidden".

## HEAD {path}/config

Returns "200 OK" if the repository has a configuration, an HTTP error otherwise.

## GET {path}/config

Returns the content of the configuration file if the repository has a configuration, an HTTP error otherwise.

Response format: binary/octet-stream

## POST {path}/config

Returns "200 OK" if the configuration of the request body has been saved, an HTTP error otherwise.

## GET {path}/{type}/

### API version 1

Returns a JSON array containing the names of all the blobs stored for a given type, example:

``` json
[
  "245bc4c430d393f74fbe7b13325e30dbde9fb0745e50caad57c446c93d20096b",
  "85b420239efa1132c41cea0065452a40ebc20c6f8e0b132a5b2f5848360973ec",
  "8e2006bb5931a520f3c7009fe278d1ebb87eb72c3ff92a50c30e90f1b8cf3e60",
  "e75c8c407ea31ba399ab4109f28dd18c4c68303d8d86cc275432820c42ce3649"
]
```

### API version 2

Returns a JSON array containing an object for each file of the given type. The objects have two keys: `name` for the file name, and `size` for the size in bytes.

``` json
[
  {
    "name": "245bc4c430d393f74fbe7b13325e30dbde9fb0745e50caad57c446c93d20096b",
    "size": 2341058
  },
  {
    "name": "85b420239efa1132c41cea0065452a40ebc20c6f8e0b132a5b2f5848360973ec",
    "size": 2908900
  },
  {
    "name": "8e2006bb5931a520f3c7009fe278d1ebb87eb72c3ff92a50c30e90f1b8cf3e60",
    "size": 3030712
  },
  {
    "name": "e75c8c407ea31ba399ab4109f28dd18c4c68303d8d86cc275432820c42ce3649",
    "size": 2804
  }
]
```

## HEAD {path}/{type}/{name}

Returns "200 OK" if the blob with the given name and type is stored in the repository, "404 not found" otherwise. If the blob exists, the HTTP header `Content-Length` is set to the file size.

## GET {path}/{type}/{name}

Returns the content of the blob with the given name and type if it is stored in the repository, "404 not found" otherwise.

If the request specifies a partial read with a Range header field, then the status code of the response is 206 instead of 200 and the response only contains the specified range.

Response format: binary/octet-stream

## POST {path}/{type}/{name}

Saves the content of the request body as a blob with the given name and type, an HTTP error otherwise.

Request format: binary/octet-stream

## DELETE {path}/{type}/{name}

Returns "200 OK" if the blob with the given name and type has been deleted from the repository, an HTTP error otherwise.

---

<!-- source: restic/cache.rst -->

# Local Cache

In order to speed up certain operations, restic manages a local cache of data. The location of the cache directory depends on the operating system and the environment; see `caching`.

Each repository has its own cache sub-directory, consisting of the repository ID which is chosen at `init`. All cache directories for different repositories are independent of each other.

## Snapshots, data and indexes

Snapshot, Data and Index files are cached in the sub-directories `snapshots`, `data` and `index`, as read from the repository.

## Expiry

Whenever a cache directory for a repository is used, that directory's modification timestamp is updated to the current time. By looking at the modification timestamps of the repository cache directories it is easy to decide which directories are old and haven't been used in a long time. Those are probably stale and can be removed.

---

<!-- source: restic/manual_rest.rst -->

# Manual

## Usage help

Usage help is available:

```
$ restic --help

restic is a backup program which allows saving multiple revisions of files and
directories in an encrypted repository stored on different backends.

The full documentation can be found at https://restic.readthedocs.io/ .

Usage:
  restic [command]

Available Commands:
  backup        Create a new backup of files and/or directories
  cache         Operate on local cache directories
  cat           Print internal objects to stdout
  check         Check the repository for errors
  copy          Copy snapshots from one repository to another
  diff          Show differences between two snapshots
  dump          Print backed-up files or folders to stdout
  find          Find a file, a directory or restic IDs
  forget        Remove snapshots from the repository
  init          Initialize a new repository
  key           Manage keys (passwords)
  list          List objects in the repository
  ls            List files in a snapshot
  migrate       Apply migrations
  mount         Mount the repository
  prune         Remove unneeded data from the repository
  recover       Recover data from the repository not referenced by snapshots
  repair        Repair the repository
  restore       Extract the data from a snapshot
  rewrite       Rewrite snapshots to exclude files or change metadata
  snapshots     List all snapshots
  stats         Scan the repository and show basic statistics
  tag           Modify tags on snapshots
  unlock        Remove locks other processes created

Advanced Options:
  features      Print list of feature flags
  options       Print list of extended options

Additional Commands:
  generate      Generate manual pages and auto-completion files (bash, fish, zsh, powershell)
  help          Help about any command
  self-update   Update the restic binary
  version       Print version information

Flags:
      --cacert file                      file to load root certificates from (default: use system certificates or $RESTIC_CACERT)
      --cache-dir directory              set the cache directory. (default: use system default cache directory)
      --cleanup-cache                    auto remove old cache directories
      --compression mode                 compression mode (only available for repository format version 2), one of (auto|off|fastest|better|max) (default: $RESTIC_COMPRESSION) (default auto)
  -h, --help                             help for restic
      --http-user-agent string           set a http user agent for outgoing http requests
      --insecure-no-password             use an empty password for the repository, must be passed to every restic command (insecure)
      --insecure-tls                     skip TLS certificate verification when connecting to the repository (insecure)
      --json                             set output mode to JSON for commands that support it
      --key-hint key                     key ID of key to try decrypting first (default: $RESTIC_KEY_HINT)
      --limit-download rate              limits downloads to a maximum rate in KiB/s. (default: unlimited)
      --limit-upload rate                limits uploads to a maximum rate in KiB/s. (default: unlimited)
      --no-cache                         do not use a local cache
      --no-extra-verify                  skip additional verification of data before upload (see documentation)
      --no-lock                          do not lock the repository, this allows some operations on read-only repositories
  -o, --option key=value                 set extended option (key=value, can be specified multiple times)
      --pack-size size                   set target pack size in MiB, created pack files may be larger (default: $RESTIC_PACK_SIZE)
      --password-command command         shell command to obtain the repository password from (default: $RESTIC_PASSWORD_COMMAND)
  -p, --password-file file               file to read the repository password from (default: $RESTIC_PASSWORD_FILE)
  -q, --quiet                            do not output comprehensive progress report
  -r, --repo repository                  repository to backup to or restore from (default: $RESTIC_REPOSITORY)
      --repository-file file             file to read the repository location from (default: $RESTIC_REPOSITORY_FILE)
      --retry-lock duration              retry to lock the repository if it is already locked, takes a value like 5m or 2h (default: no retries)
      --stuck-request-timeout duration   duration after which to retry stuck requests (default 5m0s)
      --tls-client-cert file             path to a file containing PEM encoded TLS client certificate and private key (default: $RESTIC_TLS_CLIENT_CERT)
  -v, --verbose                          be verbose (specify multiple times or a level using --verbose=n, max level/times is 2)

Use "restic [command] --help" for more information about a command.
```

Similar to programs such as `git`, restic has a number of sub-commands. You can see these commands in the listing above. Each sub-command may have its own command-line options, and there is a help option for each command which lists them, e.g. for the `backup` command:

```
$ restic backup --help

The "backup" command creates a new snapshot and saves the files and directories
given as the arguments.

EXIT STATUS
===========

Exit status is 0 if the command was successful.
Exit status is 1 if there was a fatal error (no snapshot created).
Exit status is 3 if some source data could not be read (incomplete snapshot created).
Exit status is 10 if the repository does not exist.
Exit status is 11 if the repository is already locked.
Exit status is 12 if the password is incorrect.

Usage:
  restic backup [flags] [FILE/DIR] ...

Flags:
  -n, --dry-run                                do not upload or write any data, just show what would be done
  -e, --exclude pattern                        exclude a pattern (can be specified multiple times)
      --exclude-caches                         excludes cache directories that are marked with a CACHEDIR.TAG file. See https://bford.info/cachedir/ for the Cache Directory Tagging Standard
      --exclude-file file                      read exclude patterns from a file (can be specified multiple times)
      --exclude-if-present filename[:header]   takes filename[:header], exclude contents of directories containing filename (except filename itself) if header of that file is as provided (can be specified multiple times)
      --exclude-larger-than size               max size of the files to be backed up (allowed suffixes: k/K, m/M, g/G, t/T)
      --files-from file                        read the files to backup from file (can be combined with file args; can be specified multiple times)
      --files-from-raw file                    read the files to backup from file (can be combined with file args; can be specified multiple times)
      --files-from-verbatim file               read the files to backup from file (can be combined with file args; can be specified multiple times)
  -f, --force                                  force re-reading the source files/directories (overrides the "parent" flag)
  -g, --group-by group                         group snapshots by host, paths and/or tags, separated by comma (disable grouping with '') (default host,paths)
  -h, --help                                   help for backup
  -H, --host hostname                          set the hostname for the snapshot manually (default: $RESTIC_HOST). To prevent an expensive rescan use the "parent" flag
      --iexclude pattern                       same as --exclude pattern but ignores the casing of filenames
      --iexclude-file file                     same as --exclude-file but ignores casing of filenames in patterns
      --ignore-ctime                           ignore ctime changes when checking for modified files
      --ignore-inode                           ignore inode number and ctime changes when checking for modified files
      --no-scan                                do not run scanner to estimate size of backup
  -x, --one-file-system                        exclude other file systems, don't cross filesystem boundaries and subvolumes
      --parent snapshot                        use this parent snapshot (default: latest snapshot in the group determined by --group-by and not newer than the timestamp determined by --time)
      --read-concurrency n                     read n files concurrently (default: $RESTIC_READ_CONCURRENCY or 2)
      --skip-if-unchanged                      skip snapshot creation if identical to parent snapshot
      --stdin                                  read backup from stdin
      --stdin-filename filename                filename to use when reading from stdin (default "stdin")
      --stdin-from-command                     interpret arguments as command to execute and store its stdout
      --tag tags                               add tags for the new snapshot in the format `tag[,tag,...]` (can be specified multiple times) (default [])
      --time time                              time of the backup (ex. '2012-11-01 22:08:41') (default: now)
      --use-fs-snapshot                        use filesystem snapshot where possible (currently only Windows VSS)
      --with-atime                             store the atime for all files and directories

Global Flags:
      --cacert file                      file to load root certificates from (default: use system certificates or $RESTIC_CACERT)
      --cache-dir directory              set the cache directory. (default: use system default cache directory)
      --cleanup-cache                    auto remove old cache directories
      --compression mode                 compression mode (only available for repository format version 2), one of (auto|off|fastest|better|max) (default: $RESTIC_COMPRESSION) (default auto)
      --http-user-agent string           set a http user agent for outgoing http requests
      --insecure-no-password             use an empty password for the repository, must be passed to every restic command (insecure)
      --insecure-tls                     skip TLS certificate verification when connecting to the repository (insecure)
      --json                             set output mode to JSON for commands that support it
      --key-hint key                     key ID of key to try decrypting first (default: $RESTIC_KEY_HINT)
      --limit-download rate              limits downloads to a maximum rate in KiB/s. (default: unlimited)
      --limit-upload rate                limits uploads to a maximum rate in KiB/s. (default: unlimited)
      --no-cache                         do not use a local cache
      --no-extra-verify                  skip additional verification of data before upload (see documentation)
      --no-lock                          do not lock the repository, this allows some operations on read-only repositories
  -o, --option key=value                 set extended option (key=value, can be specified multiple times)
      --pack-size size                   set target pack size in MiB, created pack files may be larger (default: $RESTIC_PACK_SIZE)
      --password-command command         shell command to obtain the repository password from (default: $RESTIC_PASSWORD_COMMAND)
  -p, --password-file file               file to read the repository password from (default: $RESTIC_PASSWORD_FILE)
  -q, --quiet                            do not output comprehensive progress report
  -r, --repo repository                  repository to backup to or restore from (default: $RESTIC_REPOSITORY)
      --repository-file file             file to read the repository location from (default: $RESTIC_REPOSITORY_FILE)
      --retry-lock duration              retry to lock the repository if it is already locked, takes a value like 5m or 2h (default: no retries)
      --stuck-request-timeout duration   duration after which to retry stuck requests (default 5m0s)
      --tls-client-cert file             path to a file containing PEM encoded TLS client certificate and private key (default: $RESTIC_TLS_CLIENT_CERT)
  -v, --verbose                          be verbose (specify multiple times or a level using --verbose=n, max level/times is 2)
```

Subcommands that support showing progress information such as `backup`, `restore`, `check` and `prune` will do so unless the quiet flag `-q` or `--quiet` is set. When running from a non-interactive console progress reporting is disabled by default to not fill your logs. For interactive and non-interactive consoles the environment variable `RESTIC_PROGRESS_FPS` can be used to control the frequency of progress reporting. Use for example `0.016666` to only update the progress once per minute.

Additionally, on Unix systems if `restic` receives a SIGUSR1 signal the current progress will be written to the standard output so you can check up on the status at will.

Setting the `RESTIC_PROGRESS_FPS` environment variable or sending a `SIGUSR1` signal prints a status report even when `--quiet` was specified.

## Managing tags

Managing tags on snapshots is done with the `tag` command. The existing set of tags can be replaced completely, tags can be added or removed. The result is directly visible in the `snapshots` command.

To tag snapshot `590c8fc8` with the tags `NL` and `CH` and remove all other tags that may be present, run the following command:

```
$ restic -r /srv/restic-repo tag --set NL --set CH 590c8fc8
create exclusive lock for repository
modified tags on 1 snapshots
```

Note the snapshot ID has changed, so between each change you need to look up the new ID of the snapshot. But there is an even better way - the `tag` command accepts a filter using the `--tag` option, so you can filter snapshots based on the tag you just added. This way you can add and remove tags incrementally:

```
$ restic -r /srv/restic-repo tag --tag NL --remove CH
create exclusive lock for repository
modified tags on 1 snapshots

$ restic -r /srv/restic-repo tag --tag NL --add UK
create exclusive lock for repository
modified tags on 1 snapshots

$ restic -r /srv/restic-repo tag --tag NL --remove NL
create exclusive lock for repository
modified tags on 1 snapshots

$ restic -r /srv/restic-repo tag --tag NL --add SOMETHING
no snapshots were modified
```

To operate on untagged snapshots only, specify the empty string `''` as the filter value to `--tag`. The following command will add the tag `OTHER` to all untagged snapshots:

```
$ restic -r /srv/restic-repo tag --tag '' --add OTHER
```

## Under the hood

### Browse repository objects

Internally, a repository stores data of several different types described in the [design documentation](https://github.com/restic/restic/blob/master/doc/design.rst). You can `list` objects such as blobs, packs, index, snapshots, keys or locks with the following command:

```
$ restic -r /srv/restic-repo list snapshots
d369ccc7d126594950bf74f0a348d5d98d9e99f3215082eb69bf02dc9b3e464c
```

The `find` command searches for a given [pattern](https://pkg.go.dev/path/filepath#Match) in the repository.

```
$ restic -r /srv/restic-repo find test.txt
enter password for repository:
found 1 matching entries in snapshot 196bc5760c909a7681647949e80e5448e276521489558525680acf1bd428af36
  -rw-r--r--   501    20      5 2015-08-26 14:09:57 +0200 CEST path/to/test.txt
```

The `cat` command allows you to display the JSON representation of the objects or their raw content.

```
$ restic -r /srv/restic-repo cat snapshot d369ccc7d126594950bf74f0a348d5d98d9e99f3215082eb69bf02dc9b3e464c
enter password for repository:
{
  "time": "2015-08-12T12:52:44.091448856+02:00",
  "tree": "05cec17e8d3349f402576d02576a2971fc0d9f9776ce2f441c7010849c4ff5af",
  "paths": [
    "/home/user/work"
  ],
  "hostname": "kasimir",
  "username": "username",
  "uid": 501,
  "gid": 20
}
```

### Metadata handling

Restic saves and restores most default attributes, including extended attributes like ACLs. Information about holes in a sparse file is not stored explicitly, that is during a backup the zero bytes in a hole are deduplicated and compressed like any other data backed up. Instead, the restore command optionally creates holes in files by detecting and replacing long runs of zeros, in filesystems that support sparse files.

The following metadata is handled by restic:

- Name
- Type
- Mode
- ModTime
- AccessTime
- ChangeTime
- UID
- GID
- User
- Group
- Inode
- Size
- Links
- LinkTarget
- Device
- Content
- Subtree
- ExtendedAttributes

### Getting information about repository data

Use the `stats` command to count up stats about the data in the repository. There are different counting modes available using the `--mode` flag, depending on what you want to calculate. The default is the restore size, or the size required to restore the files:

- `restore-size` (default) counts the size of the restored files.
- `files-by-contents` counts the total size of unique files as given by their contents. This can be useful since a file is considered unique only if it has unique contents. Keep in mind that a small change to a large file (even when the file name/path hasn't changed) will cause them to look like different files, thus essentially causing the whole size of the file to be counted twice.
- `raw-data` counts the size of the blobs in the repository, regardless of how many files reference them. This tells you how much restic has reduced all your original data down to (either for a single snapshot or across all your backups), and compared to the size given by the restore-size mode, can tell you how much deduplication is helping you.
- `blobs-per-file` is kind of a mix between files-by-contents and raw-data modes; it is useful for knowing how much value your backup is providing you in terms of unique data stored by file. Like files-by-contents, it is resilient to file renames/moves. Unlike files-by-contents, it does not balloon to high values when large files have small edits, as long as the file path stayed the same. Unlike raw-data, this mode DOES consider how many files point to each blob such that the more files a blob is referenced by, the more it counts toward the size.

For example, to calculate how much space would be required to restore the latest snapshot (from any host that made it):

```
$ restic stats latest
Total File Count:   10538
      Total Size:   37.824 GiB
```

If multiple hosts are backing up to the repository, the latest snapshot may not be the one you want. You can specify the latest snapshot from only a specific host by using the `--host` flag:

```
$ restic stats --host myserver latest
Total File Count:   21766
      Total Size:   481.783 GiB
```

This shows that it would take 482 GiB of disk space to restore the latest snapshot from "myserver".

In case you have multiple backups running from the same host you can also use `--tag` and `--path` to be more specific about which snapshots you are looking for.

But how much space does that snapshot take on disk? In other words, how much has restic's deduplication helped? You can check:

```
$ restic stats --host myserver --mode raw-data latest
Total Blob Count:   340847
      Total Size:   458.663 GiB
```

Comparing this size to the previous command, you can see that restic has saved about 23 GiB of space with deduplication.

Which mode you use depends on your exact use case. Some modes are more useful across all snapshots, while others make more sense on just a single snapshot, depending on what you're trying to calculate.

## Scripting

Restic supports the output of some commands in JSON format, the JSON data can then be processed by other programs (e.g. [jq](https://stedolan.github.io/jq/)). The following example lists all snapshots as JSON and uses `jq` to pretty-print the result:

```
$ restic -r /srv/restic-repo snapshots --json | jq .
[
  {
    "time": "2017-03-11T09:57:43.26630619+01:00",
    "tree": "bf25241679533df554fc0fd0ae6dbb9dcf1859a13f2bc9dd4543c354eff6c464",
    "paths": [
      "/home/work/doc"
    ],
    "hostname": "kasimir",
    "username": "fd0",
    "uid": 1000,
    "gid": 100,
    "id": "bbeed6d28159aa384d1ccc6fa0b540644b1b9599b162d2972acda86b1b80f89e"
  },
  {
    "time": "2017-03-11T09:58:57.541446938+01:00",
    "tree": "7f8c95d3420baaac28dc51609796ae0e0ecfb4862b609a9f38ffaf7ae2d758da",
    "paths": [
      "/home/user/shared"
    ],
    "hostname": "kasimir",
    "username": "fd0",
    "uid": 1000,
    "gid": 100,
    "id": "b157d91c16f0ba56801ece3a708dfc53791fe2a97e827090d6ed9a69a6ebdca0"
  }
]
```

## Temporary files

During some operations (e.g. `backup` and `prune`) restic uses temporary files to store data. These files will, by default, be saved to the system's temporary directory, on Linux this is usually located in `/tmp/`. To specify a different directory for temporary files, set the appropriate environment variable. On non-Windows operating systems, use the `TMPDIR` environment variable. On Windows, use the `TMP` environment variable. For example, to use the directory `/var/tmp/restic-tmp` instead of the default, set the environment variable as follows:

```
$ export TMPDIR=/var/tmp/restic-tmp
$ restic -r /srv/restic-repo backup ~/work
```

## Caching

Restic keeps a cache with some files from the repository on the local machine. This allows faster operations, since metadata does not need to be loaded from a remote repository. The cache is automatically created, usually in an OS-specific cache folder:

- Linux/other: `$XDG_CACHE_HOME/restic`, or `~/.cache/restic` if `XDG_CACHE_HOME` is not set
- macOS: `~/Library/Caches/restic`
- Windows: `%LOCALAPPDATA%/restic`

If the relevant environment variables are not set, restic exits with an error message.

The command line parameter `--cache-dir` or the environment variable `$RESTIC_CACHE_DIR` can be used to override the default cache location. The parameter `--no-cache` disables the cache entirely. In this case, all data is loaded from the repository.

If a cache location is explicitly specified, then the `check` command will use that location to store its temporary cache. See `checking-integrity` for more details.

The cache is ephemeral: When a file cannot be read from the cache, it is loaded from the repository.

Within the cache directory, there's a sub directory for each repository the cache was used with. Restic updates the timestamps of a repository directory each time it is used, so by looking at the timestamps of the sub directories of the cache directory it can decide which sub directories are old and probably not needed any more. You can either remove these directories manually, or run a restic command with the `--cleanup-cache` flag.

---

<!-- source: rest-server/README.md -->

# Rest Server

[![Status badge for CI tests](https://github.com/restic/rest-server/workflows/test/badge.svg)](https://github.com/restic/rest-server/actions?query=workflow%3Atest)
[![Go Report Card](https://goreportcard.com/badge/github.com/restic/rest-server)](https://goreportcard.com/report/github.com/restic/rest-server)
[![GoDoc](https://godoc.org/github.com/restic/rest-server?status.svg)](https://godoc.org/github.com/restic/rest-server)
[![License](https://img.shields.io/badge/license-BSD%20%282--Clause%29-003262.svg?maxAge=2592000)](https://github.com/restic/rest-server/blob/master/LICENSE)
[![Powered by](https://img.shields.io/badge/powered_by-Go-5272b4.svg?maxAge=2592000)](https://golang.org/)

Rest Server is a high performance HTTP server that implements restic's [REST backend API](https://restic.readthedocs.io/en/latest/100_references.html#rest-backend).  It provides secure and efficient way to backup data remotely, using [restic](https://github.com/restic/restic) backup client via the [rest: URL](https://restic.readthedocs.io/en/latest/030_preparing_a_new_repo.html#rest-server).

## Requirements

Rest Server requires Go 1.26 or higher to build.  The only tested compiler is the official Go compiler.

The required version of restic backup client to use with `rest-server` is [v0.7.1](https://github.com/restic/restic/releases/tag/v0.7.1) or higher.

## Build

For building the `rest-server` binary run `CGO_ENABLED=0 go build -o rest-server ./cmd/rest-server`

## Usage

To learn how to use restic backup client with REST backend, please consult [restic manual](https://restic.readthedocs.io/en/latest/030_preparing_a_new_repo.html#rest-server).

```console
$ rest-server --help

Run a REST server for use with restic

Usage:
  rest-server [flags]

Flags:
      --append-only                  enable append only mode
      --cpu-profile string           write CPU profile to file
      --debug                        output debug messages
      --group-accessible-repos       let filesystem group be able to access repo files
  -h, --help                         help for rest-server
      --htpasswd-file string         location of .htpasswd file (default: "<data directory>/.htpasswd)"
      --listen string                listen address (default ":8000")
      --log filename                 write HTTP requests in the combined log format to the specified filename (use "-" for logging to stdout)
      --max-size int                 the maximum size of the repository in bytes
      --no-auth                      disable .htpasswd authentication
      --no-verify-upload             do not verify the integrity of uploaded data. DO NOT enable unless the rest-server runs on a very low-power device
      --path string                  data directory (default "/tmp/restic")
      --private-repos                users can only access their private repo
      --prometheus                   enable Prometheus metrics
      --prometheus-no-auth           disable auth for Prometheus /metrics endpoint
      --proxy-auth-username string   specifies the HTTP header containing the username for proxy-based authentication
      --proxy-headers                trust proxy headers such as X-Forwarded-For (use when running behind a reverse proxy)
      --tls                          turn on TLS support
      --tls-cert string              TLS certificate path
      --tls-key string               TLS key path
      --tls-min-ver string           TLS min version, one of (1.2|1.3) (default "1.2")
  -v, --version                      version for rest-server
```

By default the server persists backup data in the OS temporary directory (`/tmp/restic` on Linux/BSD and others, in `%TEMP%\\restic` in Windows, etc). **If `rest-server` is launched using the default path, all backups will be lost**. To start the server with a custom persistence directory and with authentication disabled:

```sh
rest-server --path /user/home/backup --no-auth
```

To authenticate users (for access to the rest-server), the server supports using a `.htpasswd` file to specify users. By default, the server looks for this file at the root of the persistence directory, but this can be changed using the `--htpasswd-file` option. You can create such a file by executing the following command (note that you need the `htpasswd` program from Apache's http-tools).  In order to append new user to the file, just omit the `-c` argument.  Only bcrypt and SHA encryption methods are supported, so use -B (very secure) or -s (insecure by today's standards) when adding/changing passwords.

```sh
htpasswd -B -c .htpasswd username
```

If you want to disable authentication, you must add the `--no-auth` flag. If this flag is not specified and the `.htpasswd` cannot be opened, rest-server will refuse to start.

NOTE: In older versions of rest-server (up to 0.9.7), this flag does not exist and the server disables authentication if `.htpasswd` is missing or cannot be opened.

By default the server uses HTTP protocol.  This is not very secure since with Basic Authentication, user name and passwords will be sent in clear text in every request.  In order to enable TLS support just add the `--tls` argument and add a private and public key at the root of your persistence directory. You may also specify private and public keys by `--tls-cert` and `--tls-key` and set the minimum TLS version to 1.3 using `--tls-min-ver 1.3`.

Signed certificate is normally required by the restic backend, but if you just want to test the feature you can generate password-less unsigned keys with the following command:

```sh
openssl req -newkey rsa:2048 -nodes -x509 -keyout private_key -out public_key -days 365 -addext "subjectAltName = IP:127.0.0.1,DNS:yourdomain.com"
```

Omit the `IP:127.0.0.1` if you don't need your server be accessed via SSH Tunnels. No need to change default values in the openssl dialog, hitting enter every time is sufficient. To access this server via restic use `--cacert public_key`, meaning with a self-signed certificate you have to distribute your `public_key` file to every restic client.

The `--append-only` mode allows creation of new backups but prevents deletion and modification of existing backups. This can be useful when backing up systems that have a potential of being hacked.

To prevent your users from accessing each others' repositories, you may use the `--private-repos` flag which grants access only when a subdirectory with the same name as the user is specified in the repository URL. For example, user "foo" using the repository URLs `rest:https://foo:pass@host:8000/foo` or `rest:https://foo:pass@host:8000/foo/` would be granted access, but the same user using repository URLs `rest:https://foo:pass@host:8000/` or `rest:https://foo:pass@host:8000/foobar/` would be denied access. Users can also create their own subrepositories, like `/foo/bar/`.

Rest Server uses exactly the same directory structure as local backend, so you should be able to access it both locally and via HTTP, even simultaneously.

### Systemd

There's an example [systemd service file](https://github.com/restic/rest-server/blob/master/examples/systemd/rest-server.service) along with a [systemd socket file](https://github.com/restic/rest-server/blob/master/examples/systemd/rest-server.socket) included with the source, so you can get Rest Server up & running as a proper Systemd service with socket in no time.  Before installing, you must adapt paths and options to your specific environment. Then copy both the service file and the socket file to `/etc/systemd/system/`. 

### Docker

Rest Server works well inside a container, images are [published to Docker Hub](https://hub.docker.com/r/restic/rest-server). 

#### Start server

You can run the server with any container runtime, like Docker:

```sh
    docker pull restic/rest-server:latest
    docker run -p 8000:8000 -v /my/data:/data --name rest_server restic/rest-server
```

Note that:

- **contrary to the defaults** of `rest-server`, the persistent data volume is located to `/data`.
- By default, the image uses authentication.  To turn it off, set environment variable `DISABLE_AUTHENTICATION` to any value.
- By default, the image loads the `.htpasswd` file from the persistent data volume (i.e. from `/data/.htpasswd`). To change the location of this file, set the environment variable `PASSWORD_FILE` to the path of the `.htpasswd` file. Please note that this path must be accessible from inside the container and should be persisted. This is normally done by bind-mounting a path into the container or with another docker volume.
- It's suggested to set a container name to more easily manage users (`--name` parameter to `docker run`).
- You can set environment variable `OPTIONS` to any extra flags you'd like to pass to rest-server.

#### Run without root or a writable root filesystem

The image can run as an arbitrary user with a read-only root filesystem. Only
the persistent `/data` mount needs to be writable by that user. For example, on
a Linux host:

```sh
mkdir -p rest-server-data
docker run --read-only --user "$(id -u):$(id -g)" \
    -p 8000:8000 -v "$PWD/rest-server-data:/data" \
    --name rest_server restic/rest-server:latest
```

The entrypoint creates `/data/.htpasswd` if it is absent, and both that file and
the repositories live on the mounted data directory. If you choose a different
UID/GID or reuse an existing directory, make sure it and `.htpasswd` are
writable by that user. The user-management commands below also write to this
mount.

#### Customize the image

The [published image](https://hub.docker.com/r/restic/rest-server) is built from the `Dockerfile` available on this repository, which you may use as a basis for building your own customized images.

```sh
    git clone https://github.com/restic/rest-server.git 
    cd rest-server
    docker build -t restic/rest-server:latest .
```

#### Manage users

##### Add user

```sh
docker exec -it rest_server create_user myuser
```

or

```sh
docker exec -it rest_server create_user myuser mypassword
```

##### Delete user

```sh
docker exec -it rest_server delete_user myuser
```

## Proxy Authentication

See above for no authentication (`--no-auth`) and basic authentication.

To delegate authentication to a proxy, use the `--proxy-auth-username` flag. The specified header name, for example `X-Forwarded-User`,
must be present in the request headers and specifies the username. Basic authentication is disabled when this flag is set.
The username must consist of letters, digits and the characters `@`, `.`, `_` and `-`, the same rule that applies to usernames
in the `.htpasswd` file. Requests with a missing or invalid username are rejected.

Warning: rest-server trusts the username in the header. It is the responsibility of the proxy
to ensure that the username is correct and cannot be forged by an attacker.

## Running behind a reverse proxy

When rest-server runs behind a reverse proxy, the client address in the log
(see `--log`) is the address of the proxy. Use `--proxy-headers` to take the
client address from the `X-Forwarded-For`, `X-Real-IP` and `Forwarded` headers
set by the proxy instead. This option is disabled by default.

Warning: only enable this option if rest-server is reachable exclusively through
a proxy you control, and that proxy sets or overwrites these headers. Otherwise
clients can forge them and fake the addresses that show up in the log.

## Prometheus support and Grafana dashboard

The server can be started with `--prometheus` to expose [Prometheus](https://prometheus.io/) metrics at `/metrics`. If authentication is enabled, this endpoint requires authentication for the 'metrics' user, but this can be overridden with the `--prometheus-no-auth` flag.

This repository contains an example full stack Docker Compose setup with a Grafana dashboard in [examples/compose-with-grafana/](examples/compose-with-grafana/).

## Group-accessible Repositories

Rest-server supports making repositories accessible to the filesystem group by setting the `--group-accessible-repos` option. Note that permissions of existing files are not modified. To allow the group to read and write file, use a umask of `007`. To only grant read access use `027`. To make an existing repository group-accessible, use `chmod -R g+rwX /path/to/repo`.

## Why use Rest Server?

Compared to the SFTP backend, the REST backend has better performance, especially so if you can skip additional crypto overhead by using plain HTTP transport (restic already properly encrypts all data it sends, so using HTTPS is mostly about authentication).

But, even if you use HTTPS transport, the REST protocol should be faster and more scalable, due to some inefficiencies of the SFTP protocol (everything needs to be transferred in chunks of 32 KiB at most, each packet needs to be acknowledged by the server).

One important safety feature that Rest Server adds is the optional ability to run in append-only mode. This prevents an attacker from wiping your server backups when access is gained to the server being backed up.

Finally, the Rest Server implementation is really simple and as such could be used on the low-end devices, no problem.  Also, in some cases, for example behind corporate firewalls, HTTP/S might be the only protocol allowed.  Here too REST backend might be the perfect option for your backup needs.

## Contributors

Contributors are welcome, just open a new issue / pull request.
