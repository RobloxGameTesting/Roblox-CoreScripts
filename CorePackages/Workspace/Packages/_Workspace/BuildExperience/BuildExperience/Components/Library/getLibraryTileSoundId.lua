local LibraryTypes = require(script.Parent.LibraryTypes)

local function getLibraryTileSoundId(p)
	if p.kind ~= "Sound" or p.soundId == nil or p.soundId == "" then
		return nil
	end
	return p.soundId
end

return getLibraryTileSoundId