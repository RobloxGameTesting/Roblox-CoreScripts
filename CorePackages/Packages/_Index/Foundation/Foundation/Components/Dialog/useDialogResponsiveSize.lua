local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local React = require(parent.React)

local DialogSize = require(Foundation.Enums.DialogSize)

local useOverlay = require(Foundation.Providers.Overlay.useOverlay)
local useTokens = require(Foundation.Providers.Style.useTokens)

local getResponsiveSize = require(script.Parent.getResponsiveSize)
local useDialog = require(script.Parent.useDialog)

local function useDialogResponsiveSize(p)
	local tokens = useTokens()
	local overlay = useOverlay()
	local dialog = useDialog()

	local callback = React.useCallback(function()
		if not overlay then
			return
		end
		dialog.setResponsiveSize(getResponsiveSize(overlay.AbsoluteSize.X, p, tokens))
	end, { overlay, p, tokens, dialog.size })

	React.useLayoutEffect(function()
		if not overlay then
			return
		end

		callback()

		local absoluteSizeChangedConnection = overlay:GetPropertyChangedSignal("AbsoluteSize"):Connect(callback)

		return function()
			absoluteSizeChangedConnection:Disconnect()
		end
	end, { overlay, p, callback })
end

return useDialogResponsiveSize