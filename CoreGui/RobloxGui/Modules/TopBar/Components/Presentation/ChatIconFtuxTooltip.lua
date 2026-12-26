local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")
local CoreGui = game:GetService("CoreGui")
local AppStorageService = game:GetService("AppStorageService")

local useLocalization = require(CorePackages.Workspace.Packages.Localization).Hooks.useLocalization

local React = require(CorePackages.Packages.React)
local Cryo = require(CorePackages.Packages.Cryo)
local UIBlox = require(CorePackages.Packages.UIBlox)
local withTooltip = UIBlox.App.Dialog.TooltipV2.withTooltip
local TooltipOrientation = UIBlox.App.Dialog.Enum.TooltipOrientation

local AppCommonLib = require(CorePackages.Workspace.Packages.AppCommonLib)
local Signal = AppCommonLib.Signal

local LuauPolyfill = require(CorePackages.Packages.LuauPolyfill)
local clearTimeout = LuauPolyfill.clearTimeout
local setTimeout = LuauPolyfill.setTimeout

local v = {
	showDelay = 1000,
	dismissDelay = 7000,
	onDismissed = function(_: boolean, _: string?) end,
}

return function(p)
	local union = Cryo.Dictionary.union(v, p)
	local state, setState = React.useState(false)
	local state2, setState2 = React.useState(false)
	local ref = React.useRef(setTimeout(function() end, union.showDelay))
	local ref2 = React.useRef(setTimeout(function() end, union.dismissDelay))

	local result = React.useMemo(function()
		local flag = false
		if union.localStorageKey then
			local success, result = pcall(function()
				return AppStorageService:GetItem(union.localStorageKey)
			end)
			flag = not success or result == "true"
		end
		return flag
	end, { union.localStorageKey })
	local flag = not (result or state2)
	local active = state and flag

	local localization = useLocalization({
		headerText = union.headerKey,
		bodyText = union.bodyKey,
	})

	local callback = React.useCallback(function(p: string?)
		if union.onDismissed then
			union.onDismissed(active, p)
		end
		setState2(true)
	end, { setState2, active })

	React.useEffect(function()
		local connections = {
			GuiService.MenuOpened:Connect(function()
				if flag then
					callback("menuOpened")
				end
			end),
			union.iconClickedSignal:connect(function()
				if flag then
					callback("chatIconClicked")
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
	end, { GuiService.MenuOpened, union.iconClickedSignal, flag, callback })

	React.useEffect(function()
		clearTimeout(ref.current)
		if flag then
			ref.current = setTimeout(function()
				if flag then
					setState(true)
				end
			end, union.showDelay)
		end
	end, { flag, ref })

	React.useEffect(function()
		clearTimeout(ref2.current)
		if state then
			ref2.current = setTimeout(function()
				callback("timeout")
			end, union.dismissDelay)
		end
	end, { state, ref2 })

	React.useEffect(function()
		if active and union.localStorageKey then
			pcall(function()
				AppStorageService:SetItem(union.localStorageKey, "true")
			end)
		end
	end, { active, union.localStorageKey })

	return withTooltip({
		headerText = localization.headerText,
		bodyText = localization.bodyText,
	}, {
		DisplayOrder = 10,
		active = active,
		guiTarget = CoreGui,
		preferredOrientation = TooltipOrientation.Bottom,
	}, function(p)
		return React.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			[React.Change.AbsoluteSize] = p,
			[React.Change.AbsolutePosition] = p,
		})
	end)
end