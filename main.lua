
-----------------------------------------------------------------------------------------
-- main.lua
-- Production Version - Google Play Games Services v3 Integrated
-----------------------------------------------------------------------------------------

display.setStatusBar(display.HiddenStatusBar)

local composer = require("composer")
local sqlite3 = require("sqlite3")

-----------------------------------------------------------------------------------------
-- Cached Values
-----------------------------------------------------------------------------------------
local centerX = display.contentCenterX
local centerY = display.contentCenterY

-----------------------------------------------------------------------------------------
-- Resources
-----------------------------------------------------------------------------------------
local startupSound = audio.loadSound("startupsound.mp3")

local textGroup = display.newGroup()

local loadTimer = nil
local sceneTimer = nil

-----------------------------------------------------------------------------------------
-- Forward Declarations
-----------------------------------------------------------------------------------------
local gotoScene
local onSystemEvent
-----------------------------------------------------------------------------------------
-- Database Initialization
-----------------------------------------------------------------------------------------
local function initializeDatabase()

    local path = system.pathForFile(
        "dataScores.db",
        system.DocumentsDirectory
    )

    local db = sqlite3.open(path)

    if not db then
        print("DATABASE OPEN FAILED")
        return
    end

    db:exec([[
        CREATE TABLE IF NOT EXISTS highscore2
        (
            id INTEGER PRIMARY KEY,
            hscore INTEGER DEFAULT 0
        );
    ]])

    db:exec([[
        INSERT OR IGNORE INTO highscore2(id,hscore)
        VALUES(1,0);
    ]])

    local count = 0

    for row in db:nrows(
        "SELECT COUNT(*) AS cnt FROM highscore2"
    ) do
        count = row.cnt
    end

    print("DATABASE INITIALIZED")
    print("ROWS:", count)

    db:close()
end

-----------------------------------------------------------------------------------------
-- Cleanup
-----------------------------------------------------------------------------------------
local function cleanupResources()

    -------------------------------------------------------------------------
    -- Timers
    -------------------------------------------------------------------------
    if loadTimer then
        timer.cancel(loadTimer)
        loadTimer = nil
    end

    if sceneTimer then
        timer.cancel(sceneTimer)
        sceneTimer = nil
    end

    -------------------------------------------------------------------------
    -- Transitions
    -------------------------------------------------------------------------
    if textGroup and textGroup.numChildren then

        for i = textGroup.numChildren, 1, -1 do

            local child = textGroup[i]

            if child then
                transition.cancel(child)
            end
        end

        display.remove(textGroup)
        textGroup = nil
    end

    -------------------------------------------------------------------------
    -- Audio
    -------------------------------------------------------------------------
    audio.stop()

    if startupSound then
        audio.dispose(startupSound)
        startupSound = nil
    end

    -------------------------------------------------------------------------
    -- Runtime
    -------------------------------------------------------------------------
    Runtime:removeEventListener(
        "system",
        onSystemEvent
    )
end

-----------------------------------------------------------------------------------------
-- Animated Splash Text
-----------------------------------------------------------------------------------------
local function animateCharacters(index)

    index = index or 1

    if not textGroup then
        return
    end

    if index > textGroup.numChildren then

        sceneTimer = timer.performWithDelay(
            5000,
            gotoScene,
            1
        )

        return
    end

    local charObj = textGroup[index]

    if not charObj then
        animateCharacters(index + 1)
        return
    end

    local originalY = charObj.y

    transition.to(charObj, {
        time = 150,
        y = originalY - 40,
        transition = easing.outQuad,

        onComplete = function()

            if not charObj.removeSelf then
                return
            end

            transition.to(charObj, {
                time = 150,
                y = originalY,
                transition = easing.inQuad,

                onComplete = function()
                    animateCharacters(index + 1)
                end
            })
        end
    })
end

-----------------------------------------------------------------------------------------
-- Load Splash Assets
-----------------------------------------------------------------------------------------
local function loadGraphicsAndSound()

    local textString = "BitHouse"
    local fontSize = display.actualContentWidth * 0.18
    local fontName = "pixelgame.otf"

    local sampleText = display.newText({
        text = "A",
        x = -1000,
        y = -1000,
        font = fontName,
        fontSize = fontSize
    })

    local charWidth = sampleText.width * 0.85

    display.remove(sampleText)

    local totalWidth = charWidth * #textString

    local startX =
        centerX
        - (totalWidth / 2)
        + (charWidth / 2)

    for i = 1, #textString do

        local charObj = display.newText({
            text = textString:sub(i, i),
            x = startX + ((i - 1) * charWidth),
            y = centerY,
            font = fontName,
            fontSize = fontSize
        })

        charObj:setFillColor(1,1,1)

        textGroup:insert(charObj)
    end

    if startupSound then
        audio.play(startupSound)
    end

    animateCharacters(1)
end

-----------------------------------------------------------------------------------------
-- Scene Navigation
-----------------------------------------------------------------------------------------
gotoScene = function()

    cleanupResources()

    composer.gotoScene(
        "menu",
        {
            effect = "fade",
            time = 500
        }
    )
end

-----------------------------------------------------------------------------------------
-- System Events
-----------------------------------------------------------------------------------------
onSystemEvent = function(event)

    -------------------------------------------------------------------------
    -- Suspend / Exit
    -------------------------------------------------------------------------
    if event.type == "applicationSuspend"
    or event.type == "applicationExit" then

        if loadTimer then
            timer.cancel(loadTimer)
            loadTimer = nil
        end

        if sceneTimer then
            timer.cancel(sceneTimer)
            sceneTimer = nil
        end

    -------------------------------------------------------------------------
    -- Resume
    -------------------------------------------------------------------------
    elseif event.type == "applicationResume" then

        if not textGroup then

            composer.gotoScene("menu")
        end
    end
end

-----------------------------------------------------------------------------------------
-- Startup Sequence
-----------------------------------------------------------------------------------------
initializeDatabase()

-- Initialize once. The v3 plugin starts automatic sign-in during init.
if system.getInfo("platform") == "android" and system.getInfo("environment") == "device" then
    local ok, result = pcall(function()
        local games = require("plugin.gpgs.v3")
        if games.init() == false then
            error("Play Games initialization failed")
        end
        return games
    end)
    if ok then
        composer.setVariable("playGames", result)
    else
        print("[GPGS] Continuing with local scores:", result)
    end
end

-----------------------------------------------------------------------------------------
-- Runtime Listener
-----------------------------------------------------------------------------------------
Runtime:addEventListener(
    "system",
    onSystemEvent
)

-----------------------------------------------------------------------------------------
-- Start Splash Screen
-----------------------------------------------------------------------------------------
loadTimer = timer.performWithDelay(
    1000,
    loadGraphicsAndSound,
    1
)
