<?php

class Error extends Controller {

    function __construct() {
        parent::__construct();
    }
    
    function index() {
        header('HTTP/1.1 404 Not Found');
        $this->view->setTitle('Nie znaleziono danej strony');
        
        $this->view->renderContent('error/index');
        $this->view->renderPage();
        
    }
    
}