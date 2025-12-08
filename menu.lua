local widget = require("widget")
local composer = require( "composer" )
local scene = composer.newScene()
local sqlite3 = require("sqlite3")
local sheetInfo = require("assets")
local sheetInfo2 = require("assetstwo")
local sheetInfo3 = require("assetsthree")



local background
local ballons = {}
local sequences = {'purple-balloon', 'green-balloon', 'yellow-balloon'}
local popone = audio.loadSound( "popone.mp3")
local poptwo = audio.loadSound( "poptwo.mp3")
local popthree = audio.loadSound( "popthree.mp3")
local soundboard = {popone, poptwo, popthree}
local scorenumber = 0
local blink
local lastTime = system.getTimer()
local istouchable = false
local isVisible = true
local level = 0
local levelincrement = 50
local i = 0
math.randomseed(os.time())
local function getHighScore()
    -- body
    local path = system.pathForFile(("dataScores.db"), system.DocumentsDirectory)
    local db = sqlite3.open(path)
    local s = 0
     for row in db:nrows ("SELECT * FROM highscore2") do
        i = row.hscore
        s = s + 1
    end
     db:close( )
     return i
end
function updateDatabase()
    local path = system.pathForFile(("dataScores.db"), system.DocumentsDirectory)
    local db = sqlite3.open(path)
    local command = "UPDATE highscore2 SET hscore = " .. i .. ";"
    db:exec(command)
    db:close( )
    highscoretext.text = 'highest level : ' .. i
end

function scene:create( event )
    local sceneGroup = self.view
    bgImgSheet = graphics.newImageSheet( "assets.png", sheetInfo:getSheet() )
    bgImgSheet3 = graphics.newImageSheet("assetsthree.png", sheetInfo3:getSheet())
    
    local framesNumbers = sheetInfo:getAnimation("red-balloon");
    

    --bgImgSheet2 = graphics.newImageSheet( "assetstwo.png", sheetInfo2:getSheet() )
    local framesNumbers1 = sheetInfo2:getAnimation("purple-balloon");
    local framesNumbers2 = sheetInfo2:getAnimation("green-balloon");
    local framesNumbers3 = sheetInfo2:getAnimation("yellow-balloon");


    local background = display.newImage(bgImgSheet, sheetInfo:getFrameIndex("background_night_sky"))
   
    background.x = display.contentCenterX
    background.y = display.contentCenterY
    background.id = 'bg'
    background:scale( 0.4,0.69)

   
    score = display.newText(scorenumber,display.actualContentWidth * 0.50, 25, "pixelgame.otf", display.actualContentWidth * 0.20 )
    score:setFillColor( 0,255,0)
    score.alpha = 0
    highscoretext = display.newText('highest Level : ' .. getHighScore() ,display.actualContentWidth * 0.26, display.actualContentHeight * 0.90, "pixelgame.otf", display.actualContentWidth * 0.08 )
    title = display.newText("Ballon Pop",display.actualContentWidth * 0.50, 45, "ZeroCool.otf", display.actualContentWidth * 0.15 )
    title:setFillColor( 0,0,255)

    --hhscore = display.newText('highscore : ' .. i,display.actualContentWidth * 0.50, -50, "pixelgame.otf", display.actualContentWidth * 0.10 )
    --hhscore:setFillColor( 0,255,0)

    bgImgSheet2 = graphics.newImageSheet( "assetstwo.png", sheetInfo2:getSheet() )

    sequenceData = {
       {
        name="red-balloon",          -- name of the animation (used with setSequence)
        sheet=bgImgSheet,            -- the image sheet
        frames=framesNumbers,
        time=1000,
        loopCount = 1,
        onComplete=function(event)

        end                    
      },
      {
        name="green-balloon",          -- name of the animation (used with setSequence)
        sheet=bgImgSheet2,            -- the image sheet
        frames=framesNumbers2,
        time=1000,
        loopCount = 1,
        onComplete=function(event)
            --greenballon:pause( )
            --greenballon:setSequence("green-balloon")

        end                    
      },
      {
        name="purple-balloon",       -- name of the animation (used with setSequence)
        sheet=bgImgSheet2,            -- the image sheet
        frames=framesNumbers1,
        time=1000,
        loopCount = 1,
        onComplete=function(event)
            
        end                    
      },
      {
        name="yellow-balloon",          -- name of the animation (used with setSequence)
        sheet=bgImgSheet2,            -- the image sheet
        frames=framesNumbers3,
        time=1000,
        loopCount = 1,
        onComplete=function(event)
           
        end                    -- speed (milliseconds for the complete sequence)
      },
      
    }
    local playbutton = widget.newButton({
        width = 100,
        height = 50,
        sheet = bgImgSheet3,
        defaultFrame = 3, -- Index of the default frame in the image sheet
        overFrame = 4,    -- Index of the pressed frame in the image sheet
        onEvent = function(event)
            if event.phase == "ended" then
                print("Button pressed!")
                istouchable = true
                score.alpha = 1
                event.target.alpha = 0
                title.alpha = 0
                if (i == 0) then
                    level = level + 1
                    i = level
                    updateDatabase()
                    highscoretext.text = 'highest level : ' .. i
                timer.performWithDelay( 200, toggleVisibility, 6 )
            end
            end
        end
    })
    playbutton.x = display.contentCenterX
    playbutton.y = display.actualContentHeight * 0.60

    
    backGroup = display.newGroup()  -- Display group for the background image
    sceneGroup:insert( backGroup )  -- Insert into the scene's view group
 
    mainGroup = display.newGroup()  -- Display group for the ship, asteroids, lasers, etc.
    sceneGroup:insert( mainGroup )  -- Insert into the scene's view group
 
    uiGroup = display.newGroup()    -- Display group for UI objects like the score
    sceneGroup:insert( uiGroup )
    
    backGroup:insert(background)

end
local function tapListener( event )
 
    -- Code executed when the button is tapped
    if (event.target ~= nil) then
        print( "Object tapped: " .. tostring(event.target.id) )
       
    end
    
    return true
end

------------------------------------------------------------------------------------------------
local function toggleVisibility()
    if isVisible then
        highscoretext.alpha = 0
        isVisible = false
    else
        highscoretext.alpha = 1
        isVisible = true

    end
end
local function onObjectTouch( event )
    if ( event.phase == "began" ) then
        if (istouchable == true) then
             print( "Touch event began on: " .. event.target.id )
            event.target.popped = true
            scorenumber = scorenumber + 1
            if (scorenumber % levelincrement == 0) then
                level = level + 1
                if (level > i) then
                    i = level
                    updateDatabase()
                    timer.performWithDelay( 200, toggleVisibility, 6 )
                    levelincrement = level + 50
                end
                
                
                
            end
            --updateDatabase()
            --timer.performWithDelay( 200, toggleVisibility, 6 )
            if (scorenumber) then
                
            end
            event.target:play( )
            audio.play(soundboard[math.random(1,3)])
        local t = timer.performWithDelay( 1000, deleteBallons, 1 )
        end
       
        
        --timer.performWithDelay(3000, cancellBlink, 1)
    elseif ( event.phase == "ended" ) then
        print( "Touch event ended on: " .. event.target.id )
    end
    return true
end

function makeBallon()
    local sheetselect = math.random(1, 4)

    if (sheetselect == 1) then
        local ballon = display.newSprite(bgImgSheet, sequenceData)
        local yVel = math.random( 100,200)
        ballon.x =  math.random( display.contentWidth * 0.10, display.actualContentWidth * 0.90 )
        ballon.y = display.actualContentHeight  + 50
        ballon.popped = false
        ballon:scale( 0.25, 0.25 )
        ballon.yVel = yVel
        ballon:setSequence("red-balloon")
        table.insert( ballons, ballon )
        ballon.id = #ballons
        ballon:addEventListener( 'touch', onObjectTouch)
        mainGroup:insert(ballon)
    elseif (sheetselect > 1) then
        local pos = math.random( 1, #sequences )
        local ballon = display.newSprite(bgImgSheet2, sequenceData)
        local yVel = math.random( 100,200)
        ballon.x =  math.random( display.contentWidth * 0.10, display.actualContentWidth * 0.90 )
        ballon.y = display.actualContentHeight + 50
        ballon.popped = false
        ballon:scale( 0.25, 0.25 )
        ballon.yVel = yVel
        ballon:setSequence(sequences[pos])
        table.insert( ballons, ballon )
        ballon.id = #ballons
        ballon:addEventListener( 'touch', onObjectTouch)
        mainGroup:insert(ballon)
    end

     

 end
local function spriteListener( event )
 
    local thisSprite = event.target  -- "event.target" references the sprite
 
    if ( event.phase == "ended" ) then
       --event.target:translate( 0, 1000 )
       print( 'end' )
    end
end




local function getDeltaTimeInSeconds()
    local currentTime = system.getTimer() -- Get current game time in milliseconds
    local deltaTimeMilliseconds = currentTime - lastTime -- Calculate difference
    lastTime = currentTime -- Update lastTime for the next frame
    return deltaTimeMilliseconds / 1000 -- Convert to seconds
end




function deleteBallons()
    for i=1,#ballons, 1 do
        if (ballons[i] ~= nil) then
           if (ballons[i].popped == true) then
             print( #ballons )
            display.remove(ballons[i])
            table.remove( ballons, i)
           end
        end
    end
end


--------------------------------------------------------------------------------------------------------------------
function gameLoop()

   local tDelta = getDeltaTimeInSeconds()

   for i=1,#ballons, 1 do
        if (ballons[i] ~= nil) then
                ballons[i].y = ballons[i].y -  (ballons[i].yVel * tDelta)
        end
         if (ballons[i] ~= nil) then
             if (ballons[i].y < -ballons[i].contentHeight - (ballons[i].contentHeight / 2)) then
                display.remove( ballons[i])
                table.remove( ballons, i)
                print( #ballons )
             end
        end
    end
    score.text = scorenumber .. ''
   
    
end
---------------------------------------------------------------------------------------------------------------------

-- The 'show' function is called when the scene is brought to the foreground.
function scene:show( event )
    local sceneGroup = self.view
    local phase = event.phase
    if phase == "will" then
        -- Called when the scene is about to become visible
    elseif phase == "did" then
        -- Called when the scene is now fully visible
        Runtime:addEventListener( 'sprite', spriteListener )
        Runtime:addEventListener( "enterFrame", gameLoop )
        --Runtime:addEventListener( 'tap', tapListener)
        local t = timer.performWithDelay( 1200, makeBallon, -1 )
    end
end

-- The 'hide' function is called when the scene is sent to the background.
function scene:hide( event )
    local sceneGroup = self.view
    local phase = event.phase
    

    if phase == "will" then
        -- Called when the scene is about to go off screen
    elseif phase == "did" then
        -- Called when the scene is now off screen
        timer.cancellAll()
        sceneGroup:removeSelf( )
        composer.gotoScene("menu")

    end
end

-- The 'destroy' function is called when the scene is removed from memory.
function scene:destroy( event )
    local sceneGroup = self.view

    -- Clean up any event listeners or timers here
end

-- Listener setup
scene:addEventListener( "create", scene )
scene:addEventListener( "show", scene )
scene:addEventListener( "hide", scene )
scene:addEventListener( "destroy", scene )

return scene