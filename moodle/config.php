<?php

unset($CFG);
global $CFG;
$CFG = new stdClass();

$CFG->dbtype = 'pgsql';
$CFG->dblibrary = 'native';
$CFG->dbhost = 'db';
$CFG->dbname = getenv('POSTGRES_DB');
$CFG->dbuser = getenv('POSTGRES_USER');
$CFG->dbpass = getenv('POSTGRES_PASSWORD');
$CFG->prefix = 'mdl_';
$CFG->dboptions = ['dbpersist' => false, 'dbport' => 5432];

$CFG->wwwroot = 'https://' . getenv('MOODLE_DOMAIN');
$CFG->dataroot = '/var/moodledata';
$CFG->sslproxy = true;
$CFG->reverseproxy = false;
$CFG->directorypermissions = 02770;
$CFG->lang = getenv('MOODLE_LANG');

$CFG->session_handler_class = '\core\session\redis';
$CFG->session_redis_host = 'redis';
$CFG->session_redis_auth = getenv('REDIS_PASSWORD');
$CFG->session_redis_database = 0;
$CFG->session_redis_prefix = 'moodle_session_';

require_once(__DIR__ . '/lib/setup.php');
