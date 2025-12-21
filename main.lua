-----------------------------------------------------------------------------------------
--
-- main.lua
--
-----------------------------------------------------------------------------------------

-- Your code here
display.setStatusBar( display.HiddenStatusBar )
local composer = require( "composer" )


 
local scene = composer.newScene()
local tPrevious = system.getTimer()
local startupsound = audio.loadSound( "startupsound.mp3")
local sqlite3 = require("sqlite3")
local path = system.pathForFile(("dataScores.db"), system.DocumentsDirectory)
local db = sqlite3.open(path)
local i = 0
local s = 0
db:exec[[CREATE TABLE IF NOT EXISTS highscore2(hscore INTEGER);]]

	
	--get the number of row in database
	for row in db:nrows ("SELECT * FROM highscore2") do
		s = s + 1
    end

    --(work around solution to a bug )the desired number of rows needed is one, insert a defaut score of 0 into database
    if(s <= 0) then
    	db:exec[[INSERT INTO highscore2 VALUES(0);]]
    end
    s = 0
    for row in db:nrows ("SELECT * FROM highscore2") do
		s = s + 1
    end
     --local command = "UPDATE highscore2 SET hscore = " .. 0 .. ";"
     --db:exec(command)
    
   print("TABLES " .. tostring( s ) )
    
db:close( )



local function loadgraphicsandsound()
	
	intro = display.newText("BitHouse",display.actualContentWidth * 0.50, 250, "pixelgame.otf", display.actualContentWidth * 0.20 )
	intro:setFillColor( 255,255,255)
	audio.play(startupsound)
	
end
timer.performWithDelay( 1000, loadgraphicsandsound,1)


local function gotoScene()
    intro:removeSelf( )
    composer.gotoScene("menu")
end

local sceneSwitcher = timer.performWithDelay(5000, gotoScene, 1)






