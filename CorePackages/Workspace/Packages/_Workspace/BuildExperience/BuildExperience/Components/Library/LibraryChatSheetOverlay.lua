local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local GuiService = game:GetService("GuiService")

local useTokens = Foundation.Hooks.useTokens

local function sameSnapPoints(current, snapPoints): boolean -- 1 equivalent call inferred from this helper
	if #current ~= #snapPoints then
		return false
	end
	for k, item in current do
		if snapPoints[k] ~= item then
			return false
		end
	end
	return true
end

local function useSheetBounds(props, state, sheet, content, y: number, setState)
	local tokens = useTokens()
	local onBoundsChanged = props.onBoundsChanged
	React.useEffect(function()
		if not props.isOpen or sheet == nil or content == nil or state == nil then
			onBoundsChanged(nil, nil)
			setState(nil)
			return nil
		end
		local function updateBounds()
			local absolutePosition = state.AbsolutePosition
			if sheet.AbsoluteSize.X < state.AbsoluteSize.X - 1 then
				onBoundsChanged(nil, if sheet.AbsoluteSize.X > 0 then sheet.AbsolutePosition.X else nil)
				local offset = sheet.AbsolutePosition - absolutePosition
				setState({ rect = Rect.new(offset, offset + sheet.AbsoluteSize), areaSize = state.AbsoluteSize })
			else
				local flag = content.AbsoluteSize.Y > 0
				onBoundsChanged(if flag then content.AbsolutePosition.Y - tokens.Padding.Medium else nil, nil)
				local y2 = state.AbsoluteSize.Y - y
				setState(if flag then {
					rect = Rect.new(
						Vector2.new(0, math.max(0, y2 - tokens.Size.Size_800)),
						state.AbsoluteSize
					),
					areaSize = state.AbsoluteSize,
				} else nil)
			end
		end
		updateBounds()
		local connections = {}
		for _, instance in { sheet, content, state } do
			table.insert(connections, instance:GetPropertyChangedSignal("AbsolutePosition"):Connect(updateBounds))
			table.insert(connections, instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateBounds))
		end
		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
			onBoundsChanged(nil, nil)
			setState(nil)
		end
	end, { props.isOpen, sheet, content, state, y, tokens, onBoundsChanged, setState })
end

local function LibraryChatSheetOverlay(props)
	local overlay = Foundation.Hooks.useOverlay()
	local state, setState = React.useState(nil)
	local gui, setGui = React.useState(nil)
	local state2, setState2 = React.useState({})
	React.useLayoutEffect(function()
		if overlay == nil then
			return nil
		end
		local screenGui = overlay:FindFirstAncestorWhichIsA("ScreenGui") or overlay
		local function updateLayout()
			setState({
				originY = overlay.AbsolutePosition.Y,
				screenHeight = screenGui.AbsoluteSize.Y,
				availableHeight = overlay.AbsoluteSize.Y,
				isBottomSheet = GuiService.ViewportDisplaySize == Enum.DisplaySize.Small
					and screenGui.AbsoluteSize.X <= screenGui.AbsoluteSize.Y,
			})
		end
		updateLayout()
		local connections = {
			overlay:GetPropertyChangedSignal("AbsolutePosition"):Connect(updateLayout),
			overlay:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateLayout),
			screenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateLayout),
			GuiService:GetPropertyChangedSignal("ViewportDisplaySize"):Connect(updateLayout),
		}
		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, { overlay })
	local state3, ref = React.useState(nil)
	local state4, setState3 = React.useBinding(nil)
	local callback = React.useCallback(function(sheet, content)
		setState2({ sheet = sheet, content = content })
	end, {})
	local state5, setState4 = React.useState(nil)

	local v = if props.top ~= nil and state ~= nil then math.max(0, props.top - state.originY) else 0
	local screenHeight = if state ~= nil then state.screenHeight else 0
	local availableHeight = if state ~= nil then state.availableHeight else 0
	local snapPoints = props.snapPoints
	if screenHeight > 0 then
		snapPoints = {}
		for _, snapPoint in props.snapPoints do
			local min = math.min(snapPoint * screenHeight, availableHeight - v)
			table.insert(snapPoints, math.max(2, min))
		end
	end

	local ref2 = React.useRef(snapPoints)
	if not sameSnapPoints(ref2.current, snapPoints) then -- inferred equivalent call
		ref2.current = snapPoints
	end
	local current = ref2.current
	useSheetBounds(props, state3, state2.sheet, state2.content, state5 or current[1], setState3)
	local isBottomSheet = state ~= nil and state.isBottomSheet
	local children = props.renderSheet(current, callback, setState4)
	local yOffset = if isBottomSheet then 0 else v
	return React.createElement(React.Fragment, nil, {
		Inset = if overlay ~= nil
			then ReactRoblox.createPortal(
				React.createElement(Foundation.View, {
					ref = ref,
					Position = UDim2.fromOffset(0, yOffset),
					Size = UDim2.new(1, 0, 1, -yOffset),
					backgroundStyle = { Transparency = 1 },
				}, {
					Window = React.createElement(Foundation.View, {
						Position = state4:map(function(value)
							return if value then UDim2.fromOffset(value.rect.Min.X, value.rect.Min.Y) else UDim2.new()
						end),
						Size = state4:map(function(value): UDim2
							if value then
								return UDim2.fromOffset(value.rect.Width, value.rect.Height)
							end
							return UDim2.fromScale(1, 1)
						end),
						backgroundStyle = { Transparency = 1 },
						tag = "clip",
					}, {
						Host = React.createElement(Foundation.View, {
							ref = setGui,
							Position = state4:map(function(value): UDim2
								if value then
									return UDim2.fromOffset(-value.rect.Min.X, -value.rect.Min.Y)
								end
								return UDim2.new()
							end),
							Size = state4:map(function(value): UDim2
								if value then
									return UDim2.fromOffset(value.areaSize.X, value.areaSize.Y)
								end
								return UDim2.fromScale(1, 1)
							end),
							backgroundStyle = { Transparency = 1 },
							testId = "Library.ChatOverlay",
						}),
					}),
				}),
				overlay
			)
			else nil,

		Sheet = if gui ~= nil then React.createElement(Foundation.OverlayProvider, { gui = gui }, children) else nil,
	})
end

return LibraryChatSheetOverlay