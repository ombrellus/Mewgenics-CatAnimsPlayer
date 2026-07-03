package;

import openfl.text.TextFormatAlign;
import openfl.display.Sprite;
import openfl.display.MovieClip;
import openfl.Assets;
import openfl.events.Event;
import openfl.display.StageScaleMode;
import openfl.display.StageAlign;

import haxe.ui.Toolkit;
import haxe.ui.components.Button;
import haxe.ui.components.TextField;
import haxe.ui.components.Label;      
import haxe.ui.containers.ScrollView;
import haxe.ui.containers.VBox;
import haxe.ui.containers.HBox;       

class Main extends Sprite {
    
    var myAnimation:MovieClip;
    
    // UI Elements
    var sidebarContainer:VBox;
    var searchInput:TextField;
    var sideBox:HBox;              
    var scrollMenu:ScrollView;
    var animVisualName:Label;               

    public function new() {
        super();
        
        stage.scaleMode = StageScaleMode.NO_SCALE;
        stage.align = StageAlign.TOP_LEFT;
        
        Toolkit.init();

        myAnimation = Assets.getMovieClip("catanis:CatTest");
        if (myAnimation == null) return;
        
        myAnimation.scaleX = 2.0;
        myAnimation.scaleY = 2.0;
        addChild(myAnimation);

        // top text thing (Aggiungi coso per la direzione?)
        animVisualName = new Label();
        animVisualName.text = "No animation selected";
        animVisualName.customStyle.fontSize = 28; 
        animVisualName.customStyle.color = 0x333333; 
        animVisualName.textAlign = TextFormatAlign.CENTER;
        addChild(animVisualName);

        // Side container and children below
        sidebarContainer = new VBox();
        sidebarContainer.width = 200;
        sidebarContainer.padding = 5;

        searchInput = new TextField();
        searchInput.placeholder = "Search anims";
        searchInput.width = 190;
        sidebarContainer.addComponent(searchInput);

        sideBox = new HBox();
        sideBox.width = 190;
        
        var frontButton = new Button();
        frontButton.text = "Front";
        frontButton.percentWidth = 50; 
        
        var backButton = new Button();
        backButton.text = "Back";
        backButton.percentWidth = 50;
        
        // Add functions to them if you want
        frontButton.onClick = function(e) { animationSide("F"); };
        backButton.onClick = function(e) { animationSide("B"); };
        
        sideBox.addComponent(frontButton);
        sideBox.addComponent(backButton);
        
        sidebarContainer.addComponent(sideBox);

        // scroll thingy
        scrollMenu = new ScrollView();
        scrollMenu.width = 190;
        
        var layoutBox = new VBox();
        layoutBox.padding = 5;
        
        var allButtons:Array<Button> = [];

        // Checks for existing animations cuz i don't want to include Front and Back in the list
        // Tho it breaks non side dependent animations but i think those are just for testing so i don't care rn
        for (label in myAnimation.currentLabels) {
            var newAnimName = label.name.substring(0, label.name.length - 1);
            if(listHasAnim(newAnimName, allButtons)) {
                continue;
            }
            var btn = new Button();
            btn.text = newAnimName;
            btn.width = 160;
            
            btn.onClick = function(e) {
                selectBasicAnimation(newAnimName);
            };
            
            layoutBox.addComponent(btn);
            allButtons.push(btn); 
        }
        
        scrollMenu.addComponent(layoutBox);
        sidebarContainer.addComponent(scrollMenu);
        addChild(sidebarContainer);

        // I didn't know haxe could do this it's magical
        searchInput.onChange = function(e) {
            var searchText = searchInput.text.toLowerCase();
            for (btn in allButtons) {
                if (btn.text.toLowerCase().indexOf(searchText) != -1) {
                    btn.hidden = false;
                } else {
                    btn.hidden = true;
                }
            }
        };

        selectBasicAnimation("idle");
        stage.addEventListener(Event.RESIZE, onWindowResize);
        onWindowResize(null); 
    }

    // i mispelled private like 40 times

    private function selectBasicAnimation(anim:String):Void {

        animVisualName.text = anim;

        animationSide("F");
    }

    private function listHasAnim(anim:String, buttons:Array<Button>):Bool {
        for (btn in buttons) {
            if (btn.text == anim) {
                return true;
            } 
        }
        return false;
    }

    // maybe it's not the best idea using the text itself but i do not careeeeee, i got things to do
    private function animationSide(side:String):Void {
        myAnimation.gotoAndStop(animVisualName.text+side);
        for (i in 0...myAnimation.numChildren) {
            var child = myAnimation.getChildAt(i);
            if (Std.isOfType(child, MovieClip)) {
                var nestedClip:MovieClip = cast child;
                nestedClip.gotoAndPlay(1);
            }
        }
    }

    private function onWindowResize(e:Event):Void {
        
        if (sidebarContainer != null) {
            sidebarContainer.height = stage.stageHeight;
            
            // i don't think they are ever null but idk haxe
            if (scrollMenu != null && searchInput != null && sideBox != null) {
                scrollMenu.height = stage.stageHeight - searchInput.height - sideBox.height - 20; 
            }
        }

        var availableWidth = stage.stageWidth - 200;
        var centerX = 200 + (availableWidth / 2);
 
        if (animVisualName != null) {
            animVisualName.x = centerX - (animVisualName.width / 2);
            animVisualName.y = 20;
        }

        // The lil guy i CANNOT get in the fucking center
        if (myAnimation != null) {
            myAnimation.x = centerX;
            myAnimation.y = stage.stageHeight / 2;
        }
    }
}