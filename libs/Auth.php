<?php
/**
 * 
 */
class Auth
{
    
    public static function handleLogin()
    {
        if (!self::isLogin()) {
            session_destroy();
            header('location: '. URL .'admin/login');
            exit;
        }
    }
    
    public static function isLogin() {
        return array_key_exists ("login", $_SESSION) &&  $_SESSION["login"];
    }
    
}