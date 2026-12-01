<?php 

error_reporting(E_ALL);
// Błędy na ekranie tylko w trybie deweloperskim (APP_DEBUG=1), w pozostałych przypadkach do logu
ini_set('display_errors', getenv('APP_DEBUG') ? 1 : 0);
ini_set('log_errors', 1);

require 'config.php';

function __autoload($class) {
    $file = LIBS . $class .".php";
    if(file_exists($file)){
        require $file;
    }
}

Session::init();

$bootstrap = new Bootstrap();

$bootstrap->init();
