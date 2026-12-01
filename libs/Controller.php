<?php

class Controller {

    function __construct() {
        //echo 'Main controller<br />';
        $this->view = new View();
    }
    
    /**
     * 
     * @param string $name Name of the model
     * @param string $path Location of the models
     */
    /**
     * Strona 404
     */
    protected function notFound() {
        header('HTTP/1.1 404 Not Found');
        $this->view->setTitle('Nie znaleziono danej strony');
        $this->view->renderContent('error/index');
        $this->view->renderPage();
        exit;
    }

    protected function redirect($path) {
        header('Location: ' . URL . $path);
        exit;
    }

    public function loadModel($name, $modelPath = 'models/') {
        
        $path = $modelPath . $name.'_model.php';
        
        if (file_exists($path)) {
            require $modelPath .$name.'_model.php';
            
            $modelName = $name . '_Model';
            $this->model = new $modelName();
        }        
    }

}