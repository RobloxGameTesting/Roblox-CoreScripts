local AppChat = script:FindFirstAncestor("AppChat")

local EnumScreens = require(AppChat.EnumScreens)
local FFlagAppChatFixBackButtonOnRotation = require(AppChat.Flags.FFlagAppChatFixBackButtonOnRotation)
local canPopParentStack = require(AppChat.Utils.canPopParentStack)

local function createBackFunc(data)
	local navigateToRootStack = data.navigateToRootStack

	if navigateToRootStack then
		return function()
			if data.closeInputBar then
				data.closeInputBar()
			end

			if data.isRoot then
				if FFlagAppChatFixBackButtonOnRotation and canPopParentStack(data.navigation) then
					data.navigation.pop()
				else
					data.navigation.navigate(EnumScreens.EmptyConversation)
					navigateToRootStack()
				end
			else
				data.navigation.pop()
			end
		end
	end
	return data.navigation.pop
end

return createBackFunc