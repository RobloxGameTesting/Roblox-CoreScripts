local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent
local FFlagAXPPEReturnToEntrySurface = require(parent.SharedFlags).FFlagAXPPEReturnToEntrySurface
local entrySurface = require(script.Parent.entrySurface)

local function closeProfilePictureEditor(data)
	if not data then
		return
	end

	local resolved, v = entrySurface.resolve(data)
	if resolved and data.navigate then
		if FFlagAXPPEReturnToEntrySurface then
			entrySurface.park(data, resolved)
		end

		if v then
			data.navigate(resolved, v)
		else
			data.navigate(resolved)
		end
		return
	end

	if data.goBack then
		data.goBack()
		return
	end

	if data.pop then
		data.pop()
	end
end

return closeProfilePictureEditor