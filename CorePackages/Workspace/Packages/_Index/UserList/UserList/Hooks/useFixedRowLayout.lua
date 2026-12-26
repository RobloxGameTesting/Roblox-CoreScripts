local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Constants = require(UserList.Common.Constants)

local function useFixedRowLayout(flag: boolean, flag2: boolean)
	local tokens = Foundation.Hooks.useTokens()

	local length = Constants.USER_ROW_HEIGHT + 2 * tokens.Padding.Medium
	local state, setState = React.useState(0)

	local onHeaderSizeChanged = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize.Y)
	end, {})

	local state2 = if flag2 then state else 0
	return React.useMemo(function()
		if not flag then
			return nil
		end
		return {
			itemSize = UDim2.new(1, 0, 0, length),
			getItemLayout = function(_, index: number)
				return {
					length = length,
					offset = state2 + length * (index - 1),
					index = index,
				}
			end,
			onHeaderSizeChanged = onHeaderSizeChanged,
		}
	end, { flag, length, state2, onHeaderSizeChanged })
end

return useFixedRowLayout