local ViewportAutoplayAnchorTileTag = require(script.Parent.ViewportAutoplayAnchorTileTag)

local defineFastInt = game:DefineFastInt("LuaAppVideoAutoplayAnchorTileCount", 2)

local function getViewportAutoplayAnchorTileTag(x: number)
	return if x <= defineFastInt then ViewportAutoplayAnchorTileTag else nil
end

return getViewportAutoplayAnchorTileTag