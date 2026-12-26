local foundation = game:GetService("CorePackages").Packages._Index.Foundation.Foundation
local parent = foundation.Parent
local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)

local BottomSheet = require(script.Parent.BottomSheet)
local CenterSheet = require(script.Parent.CenterSheet)
local SideSheet = require(script.Parent.SideSheet)
local useScreen = require(foundation.Providers.Overlay.useScreen)
local guiService = require(foundation.Utility.Wrappers).Services.GuiService
local DialogSize = require(foundation.Enums.DialogSize)
local withDefaults = require(foundation.Utility.withDefaults)

local Types = require(script.Parent.Types)

local v = { testId = "--foundation-sheet" }

local function Sheet(p, ref)
	local result = withDefaults(p, v)
	local state, setState = React.useState(result.isOpen == nil or result.isOpen)
	local ref2 = React.useRef(nil)
	local screen = useScreen()

	local state2, setState2 = React.useState(not screen or screen.AbsoluteSize.X > screen.AbsoluteSize.Y)
	local displaySize, setDisplaySize = React.useState(guiService.ViewportDisplaySize)

	React.useImperativeHandle(result.sheetRef, function()
		return ref2.current
	end, {})

	React.useEffect(function()
		if result.isOpen == false and ref2.current then
			ref2.current.close()
		elseif result.isOpen then
			setState(true)
		end
	end, { result.isOpen })

	React.useEffect(function()
		if not state and result.isOpen then
			setState(true)
		end
	end, { state })

	ReactUtils.useEventConnection(guiService:GetPropertyChangedSignal("ViewportDisplaySize"), function()
		setDisplaySize(guiService.ViewportDisplaySize)
	end, {})

	React.useLayoutEffect(function()
		local absoluteSizeChangedConnection
		if screen then
			setState2(screen.AbsoluteSize.X > screen.AbsoluteSize.Y)
			absoluteSizeChangedConnection = screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				setState2(screen.AbsoluteSize.X > screen.AbsoluteSize.Y)
			end)
		end

		return function()
			if absoluteSizeChangedConnection then
				absoluteSizeChangedConnection:Disconnect()
			end
		end
	end, { screen })

	if not state then
		return nil
	end

	local clone = table.clone(result)
	clone.isOpen = nil
	clone.ref = ref
	clone.sheetRef = ref2
	clone.displaySize = displaySize
	function clone.onClose()
		if result.onClose then
			result.onClose()
		end
		setState(false)
	end

	if displaySize == Enum.DisplaySize.Small and not state2 then
		return React.createElement(BottomSheet, clone)
	elseif result.preferCenterSheet then
		return React.createElement(CenterSheet, clone)
	end
	return React.createElement(SideSheet, clone)
end

return React.memo(React.forwardRef(Sheet))