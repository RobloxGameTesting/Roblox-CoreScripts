local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")
local parent = InExperienceSideSheet.Parent

local React = require(parent.React)

local Constants = require(InExperienceSideSheet.Common.Constants)
local TweenDuration = Constants.TweenDuration

local getDrawerVisibleStore = require(parent.Drawer).Stores.GetDrawerVisibleStore

local AnimateScrollViewToSelectionHelper = require(parent.AppBlox).AnimateScrollViewToSelectionHelper

local function useSideSheetFocusNavScrollViewAnimation()
	local ref = React.useRef({})
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)
	local getDrawerAnimating = getDrawerVisibleStore(false).getDrawerAnimating

	local callback = React.useCallback(function()
		if ref.current then
			for _, connection in ref.current do
				connection:Disconnect()
			end
			ref.current = {}
		end
		if ref2.current then
			ref2.current:Cancel()
			ref2.current = nil
		end
	end, {})

	local callback2 = React.useCallback(function(current)
		if ref3.current == current then
			return
		end

		if not current then
			ref3.current = nil
			callback()
			return
		end

		callback()
		ref3.current = current

		ref.current, ref2.current = AnimateScrollViewToSelectionHelper(current, TweenDuration, getDrawerAnimating)
	end, { ref, callback, getDrawerAnimating })

	React.useEffect(function()
		return callback
	end, { callback })

	return callback2
end

return useSideSheetFocusNavScrollViewAnimation