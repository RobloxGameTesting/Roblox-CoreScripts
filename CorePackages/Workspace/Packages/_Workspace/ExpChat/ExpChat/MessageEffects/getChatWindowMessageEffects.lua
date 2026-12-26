local MessageEffect = require(script.Parent.MessageEffect)

local list = { MessageEffect.ChatWindowEnlarge }

local function getChatWindowMessageEffects(list2)
	local chatWindowMessageEffects = {}
	if list2 then
		for _, item in list do
			if table.find(list2, item) then
				table.insert(chatWindowMessageEffects, item)
			end
		end
	end
	return chatWindowMessageEffects
end

return getChatWindowMessageEffects