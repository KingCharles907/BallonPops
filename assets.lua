--
-- created with TexturePacker - https://www.codeandweb.com/texturepacker
--
-- $TexturePacker:SmartUpdate:606df20ca7284bfb482abe4ea087e4b7:1ad2daa9835fb21a2883053e9964729f:137e033637336880855daea17dfbd074$
--
-- local sheetInfo = require("mysheet")
-- local myImageSheet = graphics.newImageSheet( "mysheet.png", sheetInfo:getSheet() )
-- local sprite = display.newSprite( myImageSheet , {frames={sheetInfo:getFrameIndex("sprite")}} )
--

local SheetInfo = {}

SheetInfo.sheet =
{
    frames = {
    
        {
            -- background_night_sky
            x=0,
            y=0,
            width=1000,
            height=1000,

        },
        {
            -- red-balloon/1
            x=1000,
            y=0,
            width=512,
            height=512,

        },
        {
            -- red-balloon/2
            x=1512,
            y=0,
            width=512,
            height=512,

        },
        {
            -- red-balloon/3
            x=0,
            y=1000,
            width=512,
            height=512,

        },
        {
            -- red-balloon/4
            x=512,
            y=1000,
            width=512,
            height=512,

        },
        {
            -- red-balloon/5
            x=1024,
            y=1000,
            width=512,
            height=512,

        },
        {
            -- red-balloon/6
            x=1536,
            y=1000,
            width=512,
            height=512,

        },
    },

    sheetContentWidth = 2048,
    sheetContentHeight = 1512
}

SheetInfo.frameIndex =
{
    ["background_night_sky"] = 1,
    ["red-balloon/1"] = 2,
    ["red-balloon/2"] = 3,
    ["red-balloon/3"] = 4,
    ["red-balloon/4"] = 5,
    ["red-balloon/5"] = 6,
    ["red-balloon/6"] = 7,
}

SheetInfo.animation = 
{
   ["red-balloon"] = { 2, 3, 4, 5, 6, 7 }
}

function SheetInfo:getSheet()
    return self.sheet;
end

function SheetInfo:getFrameIndex(name)
    return self.frameIndex[name];
end

function SheetInfo:getAnimation(name)
    return self.animation[name];
end

return SheetInfo
