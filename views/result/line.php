<script> var alltramstrop =[];</script>
<?php 
//var_dump($this->data);
$inf = $this->data[2];
$de  = $this->data[1];
$st  = $this->data[0];
$h = count($de)?explode(':',$de[0][4])[0]:"";
$class = '';
$id = trim ($this->data[3]) . trim ($inf[1]);
$cStop = '';
?>


<form method="POST" id="showTramStop" action="{%url%}result/line/">
    <input id="lineNumber" type="hidden" name="line-number" value="<?php echo $inf[0]; ?>">
    <input id="tramStop" type="hidden" name="tramstop-number" value="<?php echo $this->data[3]; ?>">
    <input  type="hidden" name="tramline" value="1">
</form>

<div class="column1">  
<div class="title">
  <h2><?php  echo $inf[1]?></h2>
</div>
<p><?php  echo $inf[2]?></p>
<p><?php  echo $inf[3]?></p>
<div id="mapa<?php echo $id; ?>" class="mapka"></div>
</div>

<div class="column5">
    <div class="column3"> 
        <div class="title">
            <?php
                foreach($st as $stop){
                    if($stop[0] == $this->data[3]){
                        $cStop = $stop;
                        $class = 'tram current';
                    }else{
                        $class = 'tram';
                    }
                    echo '<h2 id = '.$stop[0]." class='$class' data-line=''>". $stop[2] . '</h2>';
                }
            ?>
        </div>
    </div>
    <div class="column6">
        <div class="row">
            <div class="row-hour"> <?php echo $h;?></div>
            <div class="row-mins">
                <?php 
                    foreach ($de as $dep) {
                        $time = explode(':',$dep[4]);
                        if($time[0] == $h){
                            echo "<span class='cell-min'>".$time[1] . '</span> ';
                        }
                        else {
                            $h = $time[0];
                            echo '</div></div><div class="row">'
                            . "<div class='row-hour'>$h </div>"
                            . '<div class="row-mins">';
                            echo "<span class='cell-min'>".$time[1] . '</span> ';
                            
                        }
                    }
                ?>
                
            
            
            </div>
        </div>
    </div>
</div>
<script>
    alltramstrop.push([ <?php echo "'mapa". $id ."', ". $cStop[3].", ". $cStop[4]; ?>]);
</script> 
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.9.4/leaflet.min.css">
<script src="https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.9.4/leaflet.min.js"></script>
<script src="{%url%}public/js/map.js?v={%v%}"></script>
<script>initMaps();</script>
