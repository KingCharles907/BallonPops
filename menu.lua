local widget = require("widget") 
local composer = require("composer") 
local scene = composer.newScene() 
local sqlite3 = require("sqlite3") 
local LEADERBOARD_ID = "CggIt7LawRwQAhAN" 

-- =============================================================================
-- GOOGLE PLAY GAME SERVICES (CRASH-PROOF SIMULATOR BYPASS OVERRIDE)
-- =============================================================================
local isSimulator = (system.getInfo("environment") == "simulator")
local gpgs

if isSimulator then
    print("--- SIMULATOR: Google Play Games Services is mocked ---")
    gpgs = {
        init = function()
            return true
        end,
        login = function(params)
            if params and params.listener then
                params.listener({
                    name = "login",
                    isError = false,
                    isConnected = false
                })
            end
        end,
        isConnected = function(listener)
            if listener then
                listener({
                    name = "isConnected",
                    isError = false,
                    isConnected = false
                })
            end
            return false
        end,
        leaderboards = {
            submit = function(params)
                print("[GPGS MOCK] Score not sent: " .. tostring(params.score))
                if params.listener then
                    params.listener({
                        name = "submit",
                        isError = false
                    })
                end
            end,
            show = function(params)
                print("[GPGS MOCK] Native leaderboard UI is unavailable in Simulator")
                if params and params.listener then
                    params.listener({
                        name = "show",
                        isError = false
                    })
                end
            end
        }
    }
else
    local loaded, pluginOrError = pcall(require, "plugin.gpgs.v3")
    if not loaded then
        error(
            "Unable to load plugin.gpgs.v3. Check build.settings. Details: "
            .. tostring(pluginOrError)
        )
    end
    gpgs = pluginOrError
end
local score, highscoretext, title, mainGroup, sequenceData
local retryButton 

local submitScoreToGooglePlay 
local sheetInfo = require("assets") 
local sheetInfo2 = require("assetstwo") 
local sheetInfo3 = require("assetsthree") 

local sequences = {'purple-balloon', 'green-balloon', 'yellow-balloon'} 
local popone = audio.loadSound("popone.mp3") 
local poptwo = audio.loadSound("poptwo.mp3") 
local popthree = audio.loadSound("popthree.mp3") 

local background 
local ballons = {} 
local soundboard = {popone, poptwo, popthree} 
local scorenumber = 0 
local blink 
local istouchable = false 
local isVisible = true 
local level = 0 
local levelincrement = 50 
local highScoreVal = 0 
local lastTime = system.getTimer() 
local scorenumber = 0
local comboCount = 0
local comboMultiplier = 1
local lastPopTime = 0
local comboTimeout = 2000 -- Time in milliseconds before combo resets
local nextMilestone = 100 
local scorenumber = 0
local istouchable = false
local gameOverTimer -- Tracks our 5-second countdown
local isGameOver = false -- Prevents actions after losing
local resetGame -- <--- ADD THIS LINE HERE
local uiGroup



local function logGpgsError(action, event)
    print(
        "[GPGS] " .. action .. " failed:",
        tostring(event and event.errorMessage or "unknown error"),
        "code:",
        tostring(event and event.errorCode or "unknown")
    )
end

local function submitConnectedScore(scoreToSubmit)
    gpgs.leaderboards.submit({
        leaderboardId = LEADERBOARD_ID,
        score = math.floor(tonumber(scoreToSubmit) or 0),
        listener = function(event)
            if event and event.isError then
                logGpgsError("score submission", event)
            else
                print("[GPGS] Score submitted:", scoreToSubmit)
            end
        end
    })
end

local function submitScoreToGooglePlay(scoreToSubmit)
    if isSimulator then
        print("[GPGS] Simulator: skipping real score submission")
        return
    end

    gpgs.isConnected(function(event)
        if event and event.isConnected then
            submitConnectedScore(scoreToSubmit)
        else
            print("[GPGS] Score not submitted because the player is not connected")
        end
    end)
end

local function showLeaderboardOverlay()
    if isSimulator then
        print("[GPGS] Simulator: leaderboard UI is unavailable")
        return
    end

    local function showLeaderboard()
        gpgs.leaderboards.show({
            leaderboardId = LEADERBOARD_ID,
            listener = function(event)
                if event and event.isError then
                    logGpgsError("leaderboard display", event)
                end
            end
        })
    end

    gpgs.isConnected(function(event)
        if event and event.isConnected then
            showLeaderboard()
            return
        end

        gpgs.login({
            userInitiated = true,
            listener = function(loginEvent)
                if loginEvent and loginEvent.isError then
                    logGpgsError("login", loginEvent)
                    return
                end

                gpgs.isConnected(function(connectionEvent)
                    if connectionEvent and connectionEvent.isConnected then
                        print("[GPGS] Manual login successful")
                        showLeaderboard()
                    else
                        print("[GPGS] Login finished, but player is still not connected")
                    end
                end)
            end
        })
    end)
end

local function initializeGooglePlayGames()
    if isSimulator then
        print("[GPGS] Initialization skipped in Simulator")
        return
    end

    if gpgs.enableDebug then
        gpgs.enableDebug()
    end

    local initialized = gpgs.init()
    print("[GPGS] init returned:", tostring(initialized))

    -- init() attempts automatic sign-in. Check the result asynchronously.
    timer.performWithDelay(1000, function()
        gpgs.isConnected(function(event)
            if event and event.isConnected then
                print("[GPGS] Automatic sign-in successful")
            elseif event and event.isError then
                logGpgsError("connection check", event)
            else
                print("[GPGS] Player is not automatically signed in")
            end
        end)
    end)
end

initializeGooglePlayGames()

-- Forward declare functions to avoid "nil value" scoping issues
local resetGameOverTimer, triggerGameOver
-- Resets and restarts the 5-second countdown
function resetGameOverTimer()
    -- Cancel the existing timer if it is running
    if gameOverTimer then
        timer.cancel(gameOverTimer)
    end
    
    -- Start a new 5-second (5000ms) countdown
    if istouchable and not isGameOver then
        gameOverTimer = timer.performWithDelay(5000, triggerGameOver)
    end
end

-- Executes when 5 seconds pass without a pop
function triggerGameOver()
    isGameOver = true
    istouchable = false 
    
    if scene.spawnTimer then timer.cancel(scene.spawnTimer) end
    if gameOverTimer then timer.cancel(gameOverTimer) end
    Runtime:removeEventListener("enterFrame", gameLoop)
    
    -- 1. Create a group to house the entire Game Over screen overlay
     local gameOverGroup = display.newGroup()
    if scene.mainGroup and scene.mainGroup.insert then
        scene.mainGroup:insert(gameOverGroup)
    end


    -- 2. Display 'GAME OVER' Text
    local gameOverText = display.newText({
        parent = gameOverGroup,
        text = "GAME OVER",
        x = display.contentCenterX,
        y = display.contentCenterY - 40,
        font = "ZeroCool.otf",
        fontSize = 40
    })
    gameOverText:setFillColor(1, 0, 0)
    
    -- 3. Create the 'Tap to Play Again' Button
    retryButton = widget.newButton({
        label = "Tap to Play Again",
        font = "pixelgame.otf",
        fontSize = 24,
        labelColor = { default={ 1, 1, 1 }, over={ 0.6, 1, 0.6 } },
        width = 200,
        height = 50,
        onRelease = function()
            -- Fade out and delete the entire Game Over message group
            transition.to(gameOverGroup, {
                time = 300,
                alpha = 0,
                onComplete = function()
                    display.remove(gameOverGroup)
                    resetGame() -- Run your restart engine
                end
            })
        end
    })
    retryButton.x = display.contentCenterX
    retryButton.y = display.contentCenterY + 40
    gameOverGroup:insert(retryButton)

    -- Create the visual UI button on your menu screen
    leaderboardButton = widget.newButton({
        label = "Leaderboards",
        font = "pixelgame.otf",
        fontSize = 16,
        labelColor = { default={ 1, 1, 1 }, over={ 0.8, 0.8, 0.8 } },
        width = 140,
        height = 40,
        onRelease = showLeaderboardOverlay -- Triggers the display function above
    })

    -- Center it cleanly below your play button
    leaderboardButton.x = display.contentCenterX
    leaderboardButton.y = 370

    uiGroup:insert(leaderboardButton)

end

function resetGame()
    -- Clear out all remaining balloons from screen and memory
    for i = #ballons, 1, -1 do
        if ballons[i] then
            display.remove(ballons[i])
            table.remove(ballons, i)
        end
    end
    
    highscoretext.text = 'high score : ' .. getHighScore()
    
    -- Hide the retry button
    if retryButton then
        display.remove(retryButton)
        retryButton = nil
    end
    if leaderboardButton then
        transition.fadeOut(leaderboardButton, { 
            time = 300, 
            onComplete = function() 
                leaderboardButton.isVisible = false 
            end 
        })
    end

    -- Reset core gameplay states
    scorenumber = 0
    comboCount = 0
    comboMultiplier = 1
    isGameOver = false
    istouchable = true

    -- Restart the loops and timers
    Runtime:addEventListener("enterFrame", gameLoop)
    scene.spawnTimer = timer.performWithDelay(1200, makeBallon, -1)

    
    -- Start the 5-second countdown timer again
    resetGameOverTimer()
end


-- Define scoring based on balloon colors
local balloonPoints = {
    ["red-balloon"] = 10,
    ["green-balloon"] = 15,
    ["purple-balloon"] = 20,
    ["yellow-balloon"] = 25
}


local function createFloatingText(parentGroup, x, y, textString, color)
    local floatText = display.newText({
        text = textString,
        x = x,
        y = y,
        font = "pixelgame.otf",
        fontSize = 20
    })
    floatText:setFillColor(unpack(color or {1, 1, 1}))
    
    -- Insert into the passed group safely, or fall back to the main stage
    if parentGroup and parentGroup.insert then
        parentGroup:insert(floatText)
    end
    
    -- Animate up and fade away
    transition.to(floatText, {
        time = 800,
        y = y - 60,
        alpha = 0,
        onComplete = function()
            display.remove(floatText)
        end
    })
end



local nextMilestone = 100  -- Tracks the next score milestone required for an update

math.randomseed(os.time()) 

-- Forward declarations of local UI variables to keep them scene-scoped
--local score, highscoretext, title, mainGroup, sequenceData, bgImgSheet, bgImgSheet2, bgImgSheet3

-- Safely get the highscore from SQL database 
function getHighScore() 
    local path = system.pathForFile("dataScores.db", system.DocumentsDirectory) 
    local db = sqlite3.open(path) 
    local s = 0 
    
    -- Ensure table exists so it doesn't crash on first run
    db:exec("CREATE TABLE IF NOT EXISTS highscore2 (hscore INTEGER);")
    
    for row in db:nrows("SELECT * FROM highscore2 LIMIT 1") do 
        highScoreVal = row.hscore 
        s = s + 1 
    end 
    
    -- If database is empty, insert a baseline row
    if s == 0 then
        db:exec("INSERT INTO highscore2 VALUES (0);")
        highScoreVal = 0
    end
    
    db:close() 
    return highScoreVal 
end 

-- Updates highscore in database safely
local function updateDatabase() 
    local path = system.pathForFile("dataScores.db", system.DocumentsDirectory) 
    local db = sqlite3.open(path) 
    local command = "UPDATE highscore2 SET hscore = " .. highScoreVal .. ";" 
    db:exec(command) 
    db:close() 
end 

-- This function deletes ballons from memory when popped (Loops backwards)
local function deleteBallons() 
    for i = #ballons, 1, -1 do 
        local b = ballons[i]
        if b and b.popped then 
            display.remove(b) 
            table.remove(ballons, i) 
        end 
    end 
end 

-- This function listens for touch events 
local function onObjectTouch(event)
    if event.phase == "began" and istouchable and not event.target.popped then
        local target = event.target
        target.popped = true
        resetGameOverTimer()
        
        -- Determine time since last click to handle combos
        local currentTime = system.getTimer()
        if currentTime - lastPopTime <= comboTimeout then
            comboCount = comboCount + 1
            comboMultiplier = math.min(5, math.floor(comboCount / 3) + 1) -- Multiplier climbs every 3 pops up to 5x
        else
            comboCount = 0
            comboMultiplier = 1
        end
        lastPopTime = currentTime
        
        -- Calculate Dynamic Score: (Base Point Value + Speed Premium) x Multiplier
        local basePoints = balloonPoints[target.balloonType] or 10
        local speedBonus = math.floor(target.yVel / 50) -- Faster moving elements grant more points
        local calculatedEarnedPoints = (basePoints + speedBonus) * comboMultiplier
        
        -- Apply to total
        scorenumber = scorenumber + calculatedEarnedPoints
        
        -- Setup contextual text pop colors
        local popTextColor = {1, 1, 1}
        if comboMultiplier > 1 then popTextColor = {1, 0.8, 0} end -- Golden colored indicator for active multipliers
        
        -- Display visual score burst overlay
        local popupString = "+" .. calculatedEarnedPoints
        if comboMultiplier > 1 then popupString = popupString .. " (" .. comboMultiplier .. "x Combo!)" end
        -- Find this line inside your onObjectTouch function:
-- createFloatingText(target.x, target.y, popupString, popTextColor)

-- Replace it with this to pass the parent display group safely:
        createFloatingText(target.parent, target.x, target.y, popupString, popTextColor)

        
        -- Standard High Score handling
        if scorenumber > highScoreVal then
            highScoreVal = scorenumber
            updateDatabase()
            --submitScoreToGooglePlay(highScoreVal)
        end
        
        target:play()
        audio.play(soundboard[math.random(1, 3)])
        timer.performWithDelay(1000, deleteBallons, 1)
    end
    return true
end


function scene:create(event) 
    local sceneGroup = self.view 
    
    bgImgSheet = graphics.newImageSheet('assets.png', sheetInfo:getSheet()) 
    local framesNumbers = sheetInfo:getAnimation("red-balloon") 
    bgImgSheet2 = graphics.newImageSheet("assetstwo.png", sheetInfo2:getSheet()) 
    local framesNumbers1 = sheetInfo2:getAnimation("purple-balloon") 
    local framesNumbers2 = sheetInfo2:getAnimation("green-balloon") 
    local framesNumbers3 = sheetInfo2:getAnimation("yellow-balloon") 
    
    background = display.newImage(bgImgSheet, sheetInfo:getFrameIndex("background_night_sky")) 
    background.x = display.contentCenterX 
    background.y = display.contentCenterY 
    background.id = 'bg' 
    background:scale(0.4, 0.69) 
    background.alpha = 0.8 
    
    score = display.newText(scorenumber, display.actualContentWidth * 0.50, 25, "pixelgame.otf", 50) 
    score:setFillColor(1, 1, 1) -- Modern Solar2D uses 0.0 to 1.0 range
    score.alpha = 0 
    
    highscoretext = display.newText('high score : ' .. getHighScore(), display.contentWidth * 0.269, 550, "pixelgame.otf", display.actualContentWidth * 0.08) 
    highscoretext.alpha = 0.5 
    
    title = display.newText("Balloon Pop", display.actualContentWidth * 0.50, 50, "ZeroCool.otf", 50) 
    title:setFillColor(0, 0, 1) 
    
    bgImgSheet3 = graphics.newImageSheet("assetsthree.png", sheetInfo3:getSheet()) 
    
    sequenceData = { 
        { name="red-balloon", sheet=bgImgSheet, frames=framesNumbers, time=1000, loopCount=1 }, 
        { name="green-balloon", sheet=bgImgSheet2, frames=framesNumbers2, time=1000, loopCount=1 }, 
        { name="purple-balloon", sheet=bgImgSheet2, frames=framesNumbers1, time=1000, loopCount=1 }, 
        { name="yellow-balloon", sheet=bgImgSheet2, frames=framesNumbers3, time=1000, loopCount=1 } 
    } 
    
    local playbutton = widget.newButton({
    width = 100,
    height = 50,
    sheet = bgImgSheet3,
    defaultFrame = 1,
    overFrame = 2,
    onEvent = function(ev)
        if ev.phase == "ended" then
            istouchable = true
            isGameOver = false
            transition.fadeIn(score, { time=500 })
            transition.fadeOut(ev.target, { time=500 })
            transition.fadeOut(title, { time=500 })
            
            -- HIDE LEADERBOARD ONCE PLAY IS TAPPED
            transition.fadeOut(leaderboardButton, { time=500 })
            
            resetGameOverTimer()
            
            if highScoreVal == 0 then
                level = level + 1
                highScoreVal = level
                updateDatabase()
                submitScoreToGooglePlay(highScoreVal)
                highscoretext.text = 'high score : ' .. scorenumber
            end
        end
    end
})

    playbutton.x = display.contentCenterX 
    playbutton.y = 300 
    
    local backGroup = display.newGroup() 
    backGroup:insert(background) 
    sceneGroup:insert(backGroup) 
    
    scene.mainGroup = display.newGroup()
    sceneGroup:insert(scene.mainGroup)
    
    uiGroup = display.newGroup() 
    uiGroup:insert(playbutton) 
    uiGroup:insert(highscoretext) 
    uiGroup:insert(score) 
    sceneGroup:insert(uiGroup) 
end 

function makeBallon()
    local sheetselect = math.random(1, 4)
    local ballon
    local currentType = "red-balloon"
    
    if sheetselect == 1 then
        ballon = display.newSprite(bgImgSheet, sequenceData)
        ballon:setSequence("red-balloon")
    else
        local pos = math.random(1, #sequences)
        currentType = sequences[pos]
        ballon = display.newSprite(bgImgSheet2, sequenceData)
        ballon:setSequence(currentType)
    end
    
    local yVel = math.random(100, 200)
    ballon.x = math.random(display.contentWidth * 0.10, display.actualContentWidth * 0.90)
    ballon.y = display.actualContentHeight + 50
    ballon.popped = false
    ballon:scale(0.25, 0.25)
    ballon.yVel = yVel
    ballon.balloonType = currentType -- Save the type for scoring calculations
    
    ballon.startX = ballon.x
    ballon.wobbleTime = math.random(0, 100)
    ballon.wobbleSpeed = math.random(3, 6)
    ballon.wobbleRange = math.random(15, 18)
    
    table.insert(ballons, ballon)
    ballon.id = #ballons
    ballon:addEventListener('touch', onObjectTouch)
    if scene.mainGroup and scene.mainGroup.insert then
        scene.mainGroup:insert(ballon)
    end
end



local function getDeltaTimeInSeconds() 
    local currentTime = system.getTimer() 
    local deltaTimeMilliseconds = currentTime - lastTime 
    lastTime = currentTime 
    return deltaTimeMilliseconds / 1000 
end 

function gameLoop() 
    local tDelta = getDeltaTimeInSeconds() 
    
    -- Loop backwards to avoid array index skipping elements on removal
    for i = #ballons, 1, -1 do 
        local b = ballons[i]
        if b then 
            -- Float upward
            b.y = b.y - (b.yVel * tDelta) 
            
            -- --- NEW WOBBLE PHYSICS ---
            -- Increment tracking time using delta time for frame-rate independence
            b.wobbleTime = b.wobbleTime + (b.wobbleSpeed * tDelta)
            -- Update X relative to original position based on the sine wave
            b.x = b.startX + (math.sin(b.wobbleTime) * b.wobbleRange)
            
            -- Offscreen check
            if b.y < -b.contentHeight - (b.contentHeight / 2) then 
                display.remove(b) 
                table.remove(ballons, i) 
            end 
        end 
    end 
    
    score.text = tostring(scorenumber) 
    
    if scorenumber > highScoreVal then 
        highScoreVal = scorenumber 
        updateDatabase() 
        submitScoreToGooglePlay(highScoreVal)
        --highscoretext.text = 'high score : ' .. scorenumber
        --highscoretext.text = 'high score : ' .. highScoreVal
    end

     -- --- NEW MILESTONE HIGH SCORE LOGIC ---
    if scorenumber >= nextMilestone then 
        -- If current score beats the overall database record, update it
        if scorenumber > highScoreVal then
            highScoreVal = scorenumber 
            updateDatabase() 
            submitScoreToGooglePlay(highScoreVal)
            --highscoretext.text = 'high score : ' .. highScoreVal
        end
        
        -- Advance to the next milestone (+200 points)
        nextMilestone = nextMilestone + 200 
    end 
end 

function scene:show(event)
    local phase = event.phase
    if phase == "will" then
        -- ENSURE LEADERBOARD IS FULLY VISIBLE BEFORE GAME START
        if leaderboardButton then
            leaderboardButton.isVisible = true
            leaderboardButton.alpha = 1
        end
        if title then
            title.isVisible = true
            title.alpha = 1
        end
    elseif phase == "did" then
        Runtime:addEventListener("enterFrame", gameLoop)
        self.spawnTimer = timer.performWithDelay(1200, makeBallon, -1)
    end
end


function scene:hide(event)
    local phase = event.phase
    if phase == "will" then
        if retryButton then
    display.remove(retryButton)
    retryButton = nil
end
        if self.spawnTimer then timer.cancel(self.spawnTimer) end
        if gameOverTimer then timer.cancel(gameOverTimer) end -- <--- CANCEL TIMER HERE
        Runtime:removeEventListener("enterFrame", gameLoop)
    end
end


function scene:destroy(event) 
    -- Cleanups done inside scene lifecycle
end 

scene:addEventListener("create", scene) 
scene:addEventListener("show", scene) 
scene:addEventListener("hide", scene) 
scene:addEventListener("destroy", scene) 

return scene