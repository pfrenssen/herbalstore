# Herbalstore

Website template for herbal stores, built with Drupal 9.

## Required software

- [DDEV](https://ddev.com)
- [envsubst](https://www.gnu.org/software/gettext/manual/html_node/envsubst-Invocation.html)
- [age](https://age-encryption.org) 1.3 or later, to decrypt the backup

## Installation

### DDEV

#### Download the backup

The install and update scripts restore the latest production backup from
`userfiles/`. To download it:

```
$ export BACKUP_AGE_IDENTITY_COMMAND='RBW_PROFILE=pieter rbw get "age backups t14s"'
$ ./scripts/download-backup.sh
```

`BACKUP_AGE_IDENTITY_COMMAND` is a shell command that prints an age identity
whose public key is listed in `jenkins/backup-recipients.txt` in the homelab
repository. See `scripts/download-backup.sh` for how to add a machine.

#### Install

To install a copy of the latest production environment:

```
$ git checkout master
$ ./scripts/install.sh
```

#### Update

To execute all database updates needed to upgrade the production environment to newly developed code:

```
$ ./scripts/update.sh
```

#### PHPStorm server setup

* name: `herbalstore.ddev.site`
* host: `herbalstore.ddev.site`
* port: 80
* debugger: XDebug
* use path mappings: checked
* map the root project to the absolute path `/app` on the server

## Deployment

Production is deployed by the server-management Ansible repository. It runs on
nginx, so `web/.htaccess` is not used. Ansible writes
`web/sites/default/settings.php` and `drush/drush.yml` from its own templates;
no file in this repository is used for them in production.
