local readSceneOutfitIdFromText = require(script.Parent.readSceneOutfitIdFromText)

local function readSceneOutfitIdFromPost(p)
	for _, track in p.tracks or {} do
		for _, slot in track.slots or {} do
			local content = slot.content
			if content == nil or content.type ~= "visual" then
				continue
			end
			local content2 = content.value.content
			if content2 == nil or content2.type ~= "scene" then
				continue
			end
			local rbxm_data = content2.value.rbxm_data
			if typeof(rbxm_data) == "buffer" and buffer.len(rbxm_data) > 0 then
				return readSceneOutfitIdFromText(buffer.tostring(rbxm_data))
			end
		end
	end
	return nil
end

return readSceneOutfitIdFromPost