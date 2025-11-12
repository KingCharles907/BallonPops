--
-- created with TexturePacker - https://www.codeandweb.com/texturepacker
--
-- $TexturePacker:SmartUpdate:c79bbce8712b3dd4bba7f16163e0091d:b86068a206f7aa6770f31cb1f844b5c9:98e86ed40f4451e4a5fd103f1e5b76f2$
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
            -- PlayIcon/Hover2
            x=1,
            y=1,
            width=160,
            height=80,

        },
        {
            -- PlayIcon/UHover1
            x=1,
            y=165,
            width=154,
            height=74,

        },
        {
            -- PlayText/play
            x=1,
            y=241,
            width=154,
            height=74,

        },
        {
            -- PlayText/playhover
            x=1,
            y=83,
            width=160,
            height=80,

        },
    },

    sheetContentWidth = 162,
    sheetContentHeight = 316
}

SheetInfo.frameIndex =
{
    ["PlayIcon/Hover2"] = 1,
    ["PlayIcon/UHover1"] = 2,
    ["PlayText/play"] = 3,
    ["PlayText/playhover"] = 4,
}

function SheetInfo:getSheet()
    return self.sheet;
end

function SheetInfo:getFrameIndex(name)
    return self.frameIndex[name];
end

return SheetInfo
