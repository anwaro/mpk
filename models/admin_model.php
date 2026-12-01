<?php

class Admin_Model extends Model {

    function __construct() {
        parent::__construct();
    }
    
    public function index( ) {
        
    }
    
     
    public function logout() {
        Session::destroy();
        header('location: ' . URL .  'admin/login');
        exit;
    }
    
    public function login() {
        if($this->is_post("login")){
            $username = strtoupper ($this->post("username"));
            $password = (string) $this->post("userpass");
            $data = $this->db->exe("SELECT login(".$this->str($username).")", 1);
            $data = empty($data) ? '' : trim($data[0][0]);
            
            
            if($data ==''){            
               return [0, "Nie ma  użytkowika o nicku ".$this->html($username)];
            }
            elseif(!$this->checkPassword($password, $data)){ 
                    return [0, "Podano złe hasło"];
            }
            else{
                // nowa sesja po zalogowaniu (ochrona przed session fixation)
                session_regenerate_id(true);

                Session::set('login', true);
                Session::set('userlogin', $username);           

                return [1, ""];           
            }
        }
        else {
            return [0, ""];
        }
    }

    /**
     * Hasła w bazie: bcrypt (password_hash) albo stary format HMAC-SHA256 z kluczem
     * HASH_PASSWORD_KEY (dump z 2016). Stary format jest akceptowany, żeby lokalne
     * demo (admin / root) działało bez zmian.
     */
    private function checkPassword($password, $stored) {
        if (strpos($stored, '$2y$') === 0) {
            return password_verify($password, $stored);
        }
        $legacy = Hash::create('sha256', $password, HASH_PASSWORD_KEY);
        return function_exists('hash_equals') ? hash_equals($stored, $legacy) : $stored === $legacy;
    }
        
}
