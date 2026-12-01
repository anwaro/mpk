<?php

class Model {

    function __construct() {
        $this->db = new Database(DB_TYPE, DB_HOST, DB_NAME, DB_USER, DB_PASS);
        
        //$this->db->exec("set names utf8");
    }
    
    
    /**
     * Liczba całkowita do wstawienia w zapytanie SQL
     */
    protected function int($value) {
        return intval($value);
    }

    /**
     * Tekst do wstawienia w zapytanie SQL - escapowany i w apostrofach ('...')
     */
    protected function str($value) {
        return $this->db->quote((string) $value);
    }

    /**
     * Tekst od użytkownika do wstawienia w komunikat HTML
     */
    protected function html($value) {
        return htmlspecialchars((string) $value, ENT_QUOTES, 'UTF-8');
    }

    /**
     * 
     *  Zwraca element tablicy $_POST
     * 
     * @param string $name nazwa elementu tablicy $_POST
     * @return string|NULL
     */
    public function post($name) {
        $return= filter_input_array(INPUT_POST);
        return is_array($return) && array_key_exists($name, $return)?$return[$name]:NULL;
    }
    
    
    /**
     * 
     *  Sprawdza czy wysłano formularz
     * 
     * @param string $name nazwa pola formularzu
     * @return bool
     */
    public function is_post($name) {
        return filter_input(INPUT_POST, $name)?1:0;
    }

}