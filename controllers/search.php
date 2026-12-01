<?php

class Search extends Controller {

    function __construct() {
        parent::__construct();
    }
    
    function index() {
        // widok 'szukaj/index' nigdy nie istniał - kierujemy na wyszukiwarkę połączeń
        $this->redirect('search/connection');
    }
    
    function connection($link = NULL) {
        $this->view->setTitle('Szukaj | Połączenie');
        $this->view->addJS('search');
        
        $this->view->renderContent('search/connection');
        $this->view->renderPage();
        
    }
    
    function line() {
        $this->view->setTitle('Szukaj | Linie');
        $this->view->addJS('search');
        
        $this->view->allLine = $this->model->getAllLine();
        
        $this->view->renderContent('search/line');
        $this->view->renderPage();
        
    }
    
    function tramstop() {
        $this->view->setTitle('Szukaj | Przystanki');
        $this->view->addJS('search');
        $this->view->renderContent('search/tramstop');
        $this->view->renderPage();
        
    }
    
    function ajax($type = NULL){
        if($type == 'tramstop'){
            echo $this->model->searchTramStop();
        }
    }
    
}