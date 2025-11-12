--
-- created with TexturePacker - https://www.codeandweb.com/texturepacker
--
-- $TexturePacker:SmartUpdate:32265d545ece2feaa0af0a0bb98d7ac1:3c83c8dc216c567e18e353cd5cf29162:efcfb48c0143187c161a1b6efc90121f$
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
            -- green-balloon/1
            x=1,
            y=1433,
            width=296,
            height=420,

            sourceX = 108,
            sourceY = 46,
            sourceWidth = 512,
            sourceHeight = 512
        },
        {
            -- green-balloon/2
            x=1265,
            y=969,
            width=296,
            height=420,

            sourceX = 108,
            sourceY = 46,
            sourceWidth = 512,
            sourceHeight = 512
        },
        {
            -- green-balloon/3
            x=859,
            y=969,
            width=404,
            height=444,

            sourceX = 71,
            sourceY = 22,
            sourceWidth = 512,
            sourceHeight = 512
        },
        {
            -- green-balloon/4
            x=471,
            y=493,
            width=386,
            height=454,

            sourceX = 47,
            sourceY = 13,
            sourceWidth = 512,
            sourceHeight = 512
        },
        {
            -- green-balloon/5
            x=1465,
            y=1,
            width=468,
            height=482,

            sourceX = 15,
            sourceY = 13,
            sourceWidth = 512,
            sourceHeight = 512
        },
        {
            -- green-balloon/6
            x=1,
            y=1,
            width=486,
            height=490,

            sourceX = 2,
            sourceY = 9,
            sourceWidth = 512,
            sourceHeight = 512
        },
        {
            -- purple-balloon/1
            x=1265,
            y=1391,
            width=296,
            height=420,

            sourceX = 108,
            sourceY = 46,
            sourceWidth = 512,
            sourceHeight = 512
        },
        {
            -- purple-balloon/2
            x=795,
            y=1415,
            width=296,
            height=420,

            sourceX = 108,
            sourceY = 46,
            sourceWidth = 512,
            sourceHeight = 512
        },
        {
            -- purple-balloon/3
            x=389,
            y=1405,
            width=404,
            height=444,

            sourceX = 71,
            sourceY = 22,
            sourceWidth = 512,
            sourceHeight = 512
        },
        {
            -- purple-balloon/4
            x=471,
            y=949,
            width=386,
            height=454,

            sourceX = 47,
            sourceY = 13,
            sourceWidth = 512,
            sourceHeight = 512
        },
        {
            -- purple-balloon/5
            x=1465,
            y=485,
            width=468,
            height=482,

            sourceX = 15,
            sourceY = 13,
            sourceWidth = 512,
            sourceHeight = 512
        },
        {
            -- purple-balloon/6
            x=489,
            y=1,
            width=486,
            height=490,

            sourceX = 2,
            sourceY = 9,
            sourceWidth = 512,
            sourceHeight = 512
        },
        {
            -- yellow-balloon/1
            x=1563,
            y=969,
            width=296,
            height=420,

            sourceX = 108,
            sourceY = 46,
            sourceWidth = 512,
            sourceHeight = 512
        },
        {
            -- yellow-balloon/2
            x=1563,
            y=1391,
            width=296,
            height=420,

            sourceX = 108,
            sourceY = 46,
            sourceWidth = 512,
            sourceHeight = 512
        },
        {
            -- yellow-balloon/3
            x=859,
            y=493,
            width=404,
            height=444,

            sourceX = 71,
            sourceY = 22,
            sourceWidth = 512,
            sourceHeight = 512
        },
        {
            -- yellow-balloon/4
            x=1,
            y=977,
            width=386,
            height=454,

            sourceX = 47,
            sourceY = 13,
            sourceWidth = 512,
            sourceHeight = 512
        },
        {
            -- yellow-balloon/5
            x=1,
            y=493,
            width=468,
            height=482,

            sourceX = 15,
            sourceY = 13,
            sourceWidth = 512,
            sourceHeight = 512
        },
        {
            -- yellow-balloon/6
            x=977,
            y=1,
            width=486,
            height=490,

            sourceX = 2,
            sourceY = 9,
            sourceWidth = 512,
            sourceHeight = 512
        },
    },

    sheetContentWidth = 1934,
    sheetContentHeight = 1854
}

SheetInfo.frameIndex =
{
    ["green-balloon/1"] = 1,
    ["green-balloon/2"] = 2,
    ["green-balloon/3"] = 3,
    ["green-balloon/4"] = 4,
    ["green-balloon/5"] = 5,
    ["green-balloon/6"] = 6,
    ["purple-balloon/1"] = 7,
    ["purple-balloon/2"] = 8,
    ["purple-balloon/3"] = 9,
    ["purple-balloon/4"] = 10,
    ["purple-balloon/5"] = 11,
    ["purple-balloon/6"] = 12,
    ["yellow-balloon/1"] = 13,
    ["yellow-balloon/2"] = 14,
    ["yellow-balloon/3"] = 15,
    ["yellow-balloon/4"] = 16,
    ["yellow-balloon/5"] = 17,
    ["yellow-balloon/6"] = 18,
}

SheetInfo.animation = 
{
   ["green-balloon"] = { 1, 2, 3, 4, 5, 6 },
   ["purple-balloon"] = { 7, 8, 9, 10, 11, 12 },
   ["yellow-balloon"] = { 13, 14, 15, 16, 17, 18 }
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
