local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SduiCompat = require(parent.SduiCompat)

local function normalizeAvatars(avatars)
	if typeof(avatars) ~= "table" then
		return nil
	end
	local result = {}
	for _, avatar in avatars do
		if typeof(avatar) == "table" then
			local userId = tonumber(avatar.userId)
			if userId then
				table.insert(result, {
					userId = userId,
					userPresence = avatar.userPresence,
				})
			end
		else
			local userId = tonumber(avatar)
			if userId then
				table.insert(result, { userId = userId })
			end
		end
	end
	return result
end

local function SduiAvatarGroup(props)
	local avatars = normalizeAvatars(props.avatars)
	if not avatars then
		return nil
	end

	return React.createElement(Foundation.AvatarGroup, {
		LayoutOrder = props.layoutOrder,
		Visible = props.visible,
		ZIndex = props.zIndex,
		avatars = avatars,
		backplateStyle = props.backplateStyle,
		max = props.max,
		size = props.size,
		testId = props.testId,
		type = props.type,
	})
end

return React.memo(SduiAvatarGroup)