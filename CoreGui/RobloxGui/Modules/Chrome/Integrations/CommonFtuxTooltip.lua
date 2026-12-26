local Chrome = script:FindFirstAncestor("Chrome")

local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")

local UserInputService = game:GetService("UserInputService")

local useLocalization = require(CorePackages.Workspace.Packages.Localization).Hooks.useLocalization

local React = require(CorePackages.Packages.React)
local Cryo = require(CorePackages.Packages.Cryo)
local Service = require(Chrome.Service)
local LocalStore = require(Chrome.ChromeShared.Service.LocalStore)
local TooltipContext = require(Chrome.ChromeShared.Unibar.Tooltips.TooltipContext)
local TooltipProvider = require(Chrome.ChromeShared.Unibar.Tooltips.TooltipProvider)
local useIsTooltipTurn = require(Chrome.ChromeShared.Unibar.Tooltips.useIsTooltipTurn)

local menuIconHoveredSignal = require(Chrome.Parent.TopBar.Components.Presentation.menuIconHoveredSignal)

local FtuxTooltipAnchor = require(Chrome.Integrations.FtuxTooltipAnchor)

local v = {
	id = nil,
	priority = 1,
	showDelay = 3000,
	dismissDelay = 5000,
	onDismissed = function(_: boolean, _: string?) end,
}

local function fn(props)
	local ref = React.useRef(nil)
	local result = React.useState(false)
	local state, setState = React.useState(false)

	local tooltip = React.useContext(TooltipContext)
	local isTooltipTurn = useIsTooltipTurn(props.id) or false

	local result2 = React.useMemo(function()
		local value = false
		if props.localStorageKey then
			value = LocalStore.getValue(props.localStorageKey) or false
		end

		return value
	end, { props.localStorageKey })

	local v2 = props.isIconVisible and not result2 and not state
	local shouldShowTooltip = v2 and isTooltipTurn

	local localization = useLocalization({
		headerText = props.headerKey,
		bodyText = props.bodyKey,
	})

	local callback = React.useCallback(function(p: string?)
		if props.onDismissed then
			props.onDismissed(shouldShowTooltip, p)
		end
		setState(true)
		if tooltip and props.id then
			tooltip.dismissTooltip(props.id, p)
		end
	end, { setState, shouldShowTooltip })

	React.useEffect(function()
		local inputBeganConnection
		if props.dismissOnOutsideInput and result and not state then
			inputBeganConnection = UserInputService.InputBegan:Connect(function(input)
				if
					(
						input.UserInputType == Enum.UserInputType.Touch
						or input.UserInputType == Enum.UserInputType.MouseButton1
					)
					and ref.current ~= nil
				then
					local position = input.Position
					local absolutePosition = ref.current.AbsolutePosition
					local absoluteSize = ref.current.AbsoluteSize

					if
						v2
						and not (
							position.X >= absolutePosition.X
							and position.X <= absolutePosition.X + absoluteSize.X
							and position.Y >= absolutePosition.Y
							and position.Y <= absolutePosition.Y + absoluteSize.Y
						)
					then
						callback("outsideInput")
					end
				end
			end)
		end

		return function()
			if inputBeganConnection then
				inputBeganConnection:Disconnect()
				inputBeganConnection = nil
			end
		end
	end, { state, result, v2 })

	React.useEffect(function()
		if tooltip and props.id and v2 then
			tooltip.registerTooltip(
				props.id,
				props.priority,
				props.showDelay or v.showDelay,
				props.dismissDelay or v.dismissDelay
			)
		end
		return function()
			if tooltip and props.id and v2 then
				tooltip.unregisterTooltip(props.id)
			end
		end
	end, { v2, props.id })

	React.useEffect(function()
		local connections = {
			Service:onIntegrationActivated():connect(function()
				if v2 then
					callback("unibarActivated")
				end
			end),
			Service:onIntegrationHovered():connect(function()
				if v2 then
					callback("unibarHovered")
				end
			end),
			GuiService.MenuOpened:Connect(function()
				if v2 then
					callback("menuOpened")
				end
			end),
			menuIconHoveredSignal:connect(function(flag)
				if v2 and flag then
					callback("menuIconHovered")
				end
			end),
		}

		return function()
			for _, connection in connections do
				if connection.disconnect then
					connection:disconnect()
				elseif connection.Disconnect then
					connection:Disconnect()
				end
			end
		end
	end, { Service, GuiService, menuIconHoveredSignal, v2, callback })

	React.useEffect(function()
		if shouldShowTooltip and props.localStorageKey then
			LocalStore.storeForLocalPlayer(props.localStorageKey, true)
		end
	end, { shouldShowTooltip, props.localStorageKey })

	return React.createElement(FtuxTooltipAnchor, {
		ref = ref,
		bodyText = localization.bodyText,
		headerText = localization.headerText,
		shouldShowTooltip = shouldShowTooltip,
	})
end

return function(p)
	local props = Cryo.Dictionary.union(v, p)
	return React.createElement(fn, props)
end