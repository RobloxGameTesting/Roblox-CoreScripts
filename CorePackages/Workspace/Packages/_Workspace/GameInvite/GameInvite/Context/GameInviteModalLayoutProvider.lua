local GuiService = game:GetService("GuiService")

local GameInvite = script:FindFirstAncestor("GameInvite")
local Context = GameInvite.Context
local parent = GameInvite.Parent

local SharedFlags = require(parent.SharedFlags)
local React = require(parent.React)
local gameInviteModalType = require(GameInvite.gameInviteModalType)
local GameInviteModalLayoutContext = require(Context.GameInviteModalLayoutContext)

local GetFFlagLuaAppEnableTopBanner = SharedFlags.GetFFlagLuaAppEnableTopBanner
local isInExperienceUIVREnabled = require(parent.SharedExperimentDefinition).isInExperienceUIVREnabled
local FFlagEnableInExperienceUIPCVRFix = SharedFlags.FFlagEnableInExperienceUIPCVRFix

local function fn(flag: boolean) -- 1 equivalent call inferred from this helper
	local y = 0
	if not GetFFlagLuaAppEnableTopBanner() or flag then
		y = if GuiService then GuiService:GetGuiInset().Y else 50
	end

	return y
end

local function fn2() -- 3 equivalent calls inferred from this helper
	return workspace.CurrentCamera.ViewportSize
end

local function fn3(x): boolean -- 6 equivalent calls inferred from this helper
	return x < 800
end

local function fn4(y): boolean -- 6 equivalent calls inferred from this helper
	return y < 624
end

local function fn5(vector) -- 1 equivalent call inferred from this helper
	return (fn3(vector.X) or fn4(vector.Y)) and vector.X or 800 -- inferred equivalent call
end

local function fn6(vector, isCoreScript) -- 1 equivalent call inferred from this helper
	return (fn3(vector.X) or fn4(vector.Y)) and vector.Y - fn(isCoreScript) or 624 -- inferred equivalent call
end

local function fn7(vector, isCoreScript): UDim2
	local udim = UDim.new(0, fn5(vector)) -- inferred equivalent call
	local udim_2 = UDim.new(0, fn6(vector, isCoreScript)) -- inferred equivalent call
	return UDim2.new(udim, udim_2)
end

local function fn8(vector): string -- 3 equivalent calls inferred from this helper
	if fn3(vector.X) or fn4(vector.Y) then -- inferred equivalent call
		return "compact"
	end
	return "default"
end

local function GameInviteModalLayoutProvider(props)
	local isCoreScript = props.isCoreScript

	local vector
	if isInExperienceUIVREnabled and FFlagEnableInExperienceUIPCVRFix and props.screenSizeOverride then
		vector = props.screenSizeOverride
	else
		vector = fn2() -- inferred equivalent call
	end

	local modalSize, setModalSize = React.useState(fn7(vector, isCoreScript))
	local isFullHeight, setIsFullHeight = React.useState(fn4(vector.Y)) -- inferred equivalent call
	local isFullWidth, setIsFullWidth = React.useState(fn3(vector.X)) -- inferred equivalent call
	local modalMode, setModalMode = React.useState(fn8(vector)) -- inferred equivalent call

	local fn9 = if FFlagEnableInExperienceUIPCVRFix
		then React.useCallback(function()
			local viewportSize = fn2() -- inferred equivalent call
			local result = fn4(viewportSize.Y) -- inferred equivalent call
			local result2 = fn3(viewportSize.X) -- inferred equivalent call
			local result3 = fn7(viewportSize, isCoreScript)

			setIsFullHeight(result)
			setIsFullWidth(result2)
			setModalSize(result3)
			setModalMode(fn8(viewportSize)) -- inferred equivalent call
		end, { isCoreScript })
		else function()
			local viewportSize = fn2() -- inferred equivalent call
			local result = fn4(viewportSize.Y) -- inferred equivalent call
			local result2 = fn3(viewportSize.X) -- inferred equivalent call
			local result3 = fn7(viewportSize, isCoreScript)

			setIsFullHeight(result)
			setIsFullWidth(result2)
			setModalSize(result3)
			setModalMode(fn8(viewportSize)) -- inferred equivalent call
		end

	React.useEffect(
		function()
			if isInExperienceUIVREnabled and FFlagEnableInExperienceUIPCVRFix and props.screenSizeOverride then
				return function() end
			end

			fn9()
			local viewportSizeChangedConnection = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize")
				:Connect(fn9)

			return function()
				if viewportSizeChangedConnection then
					viewportSizeChangedConnection:Disconnect()
				end
			end
		end,
		if isInExperienceUIVREnabled and FFlagEnableInExperienceUIPCVRFix then { props.screenSizeOverride, fn9 } else {}
	)
	return React.createElement(GameInviteModalLayoutContext.Provider, {
		value = {
			isFullHeight = isFullHeight,
			isFullWidth = isFullWidth,
			modalSize = modalSize,
			modalMode = modalMode,
		},
	}, props.children)
end

return GameInviteModalLayoutProvider