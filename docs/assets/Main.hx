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

typedef NameChange = {
    var frame:Int;
    var newName:String;
}

class Main extends Sprite {
    
    var animPart1:MovieClip;
    var animPart2:MovieClip;
    var myAnimation:MovieClip;
    
    // UI Elements
    var sidebarContainer:VBox;
    var searchInput:TextField;
    var sideBox:HBox;              
    var scrollMenu:ScrollView;
    var animVisualName:Label;               
    var sidelessCheck:Label;               
    var castPointsLabel:Label;        
    
    var framePoints:Array<Int>;
    var sidelessAnims:Array<String>;

    public function new() {
        super();
        sidelessAnims = [];
        
        stage.scaleMode = StageScaleMode.NO_SCALE;
        stage.align = StageAlign.TOP_LEFT;
        
        Toolkit.init();

        animPart1 = Assets.getMovieClip("catanis:CatTest");
        animPart2 = Assets.getMovieClip("catanis2:_Append_CatTest");
        
        animPart1.scaleX = 2.0;
        animPart1.scaleY = 2.0;
        addChild(animPart1);

        animPart2.scaleX = 2.0;
        animPart2.scaleY = 2.0;
        addChild(animPart2);

        animPart1.visible = true;
        animPart2.visible = false;

        myAnimation = animPart1;

        // top text thing (Aggiungi coso per la direzione?)
        animVisualName = new Label();
        animVisualName.text = "No animation selected";
        animVisualName.customStyle.fontSize = 40; 
        animVisualName.customStyle.color = 0x333333; 
        animVisualName.textAlign = TextFormatAlign.CENTER;
        addChild(animVisualName);

        castPointsLabel = new Label();
        castPointsLabel.text = "";
        castPointsLabel.customStyle.fontSize = 36; 
        castPointsLabel.customStyle.color = 0xA51C1C; 
        castPointsLabel.textAlign = TextFormatAlign.CENTER;
        addChild(castPointsLabel);

        sidelessCheck = new Label();
        sidelessCheck.text = "";
        sidelessCheck.customStyle.fontSize = 34; 
        sidelessCheck.customStyle.color = 0x505050; 
        sidelessCheck.textAlign = TextFormatAlign.CENTER;
        addChild(sidelessCheck);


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
        
        buildButtonsForClip(animPart1, allButtons, layoutBox);
        buildButtonsForClip(animPart2, allButtons, layoutBox);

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
        
        stage.addEventListener(Event.RESIZE, onWindowResize);
        onWindowResize(null); 

        selectBasicAnimation("idle",animPart1);
    }

    // i mispelled private like 40 times



    private function addCastPoint(clip:MovieClip):Void {
        var currentFrame:Int = clip.currentFrame;
        if (framePoints.contains(currentFrame)) {
            return;
        }
        framePoints.push(currentFrame);
        if (framePoints != []){
            castPointsLabel.text = "Cast points: "+framePoints.length;
        }
    }

    // Checks for existing animations cuz i don't want to include Front and Back in the list
    // Tho it breaks non side dependent animations but i think those are just for testing so i don't care rn
    private function buildButtonsForClip(targetClip:MovieClip, list:Array<Button>, box:VBox):Void {
        for (label in targetClip.currentLabels) {
            var newAnimName:String;
            if ( StringTools.endsWith(label.name, "F") ||  StringTools.endsWith(label.name, "B"))
            {
                newAnimName = label.name.substring(0, label.name.length - 1);
            }else {
                sidelessAnims.push(label.name);
                newAnimName = label.name;
            }
            if(listHasAnim(newAnimName, list)) {
                continue;
            }
            var btn = new Button();
            btn.text = newAnimName;
            btn.width = 160;
            
            btn.onClick = function(e) {
                selectBasicAnimation(newAnimName, targetClip);
            };
            
            box.addComponent(btn);
            list.push(btn); 
        }
    }

    private function selectBasicAnimation(anim:String, target:MovieClip):Void {
        castPointsLabel.text = "";
        framePoints = [];
        myAnimation.stopAllMovieClips();
        myAnimation.visible = false;
        target.visible = true;
        animVisualName.text = anim;

        myAnimation = target;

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
        var animName:String = animVisualName.text;
        if (!sidelessAnims.contains(animName)){
            animName += side;
            sidelessCheck.text = "";
        }else {
            sidelessCheck.text = "(No sides)";
        }
        myAnimation.gotoAndStop(animName);

        for (i in 0...myAnimation.numChildren) {
            var child = myAnimation.getChildAt(i);
            if (Std.isOfType(child, MovieClip)) {
                var nestedClip:MovieClip = cast child;
                nestedClip.gotoAndPlay(1);
                Reflect.setField(nestedClip, "castpoint", addCastPoint.bind(nestedClip));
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
        var centerY = stage.stageHeight / 2;
 
        if (animVisualName != null) {
            animVisualName.x = centerX - (animVisualName.width / 2);
            animVisualName.y = 20;
            sidelessCheck.x = animVisualName.x;
            sidelessCheck.y = 70;
            castPointsLabel.x = animVisualName.x;
            castPointsLabel.y = stage.stageHeight - 60;
        }

        // The lil guy i CANNOT get in the fucking center
        if (animPart1 != null) {
            animPart1.x = centerX;
            animPart1.y = centerY;
        }
        
        if (animPart2 != null) {
            animPart2.x = centerX;
            animPart2.y = centerY;
        }
    }
}