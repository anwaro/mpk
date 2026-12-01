<?php

class Phpinfo {

    function __construct() {
        Auth::handleLogin();
        phpinfo();
        exit();
    }
}