local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Types = require(ChatUIPrimitives.UniversalMessage.Types)

local function useExpressionTrayController(p)
	local categoryGroups = p.categoryGroups

	local isOpen, setIsOpen = React.useState(false)
	local activeGroupId, setActiveGroupId = React.useState("")

	React.useEffect(function()
		setActiveGroupId(function(categoryGroupId: string)
			for _, categoryGroup in categoryGroups do
				if categoryGroup.categoryGroupId == categoryGroupId then
					return categoryGroupId
				end
			end
			return if #categoryGroups > 0 then categoryGroups[1].categoryGroupId else ""
		end)
	end, { categoryGroups })

	local onEntryActivated = React.useCallback(function()
		setIsOpen(function(flag: boolean)
			return not flag
		end)
	end, {})

	local close = React.useCallback(function()
		setIsOpen(false)
	end, {})

	return {
		isOpen = isOpen,
		activeGroupId = activeGroupId,
		onEntryActivated = onEntryActivated,
		onGroupActivated = setActiveGroupId,
		close = close,
	}
end

return useExpressionTrayController