local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")

local parent = GenericAbuseReporting.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local DropdownMenu = UIBlox.App.Menu.DropdownMenu

local function ReasonDropdown(props)
	local union = React.useMemo(function()
		local mapped = Cryo.Dictionary.map(props.options, function(option)
			return option.localizationKey, option.value
		end)

		return Cryo.Dictionary.union(mapped, { ChooseOne = "Feature.ReportAbuse.Label.ChooseOne" })
	end, { props.options })

	local mapped = React.useMemo(function()
		local mapped = Cryo.Dictionary.map(props.options, function(option)
			return option.descriptionLocalizationKey, option.value
		end)
		return mapped
	end, { props.options })

	local localization = useLocalization(union)
	local localization2 = useLocalization(mapped)

	local cellDatas = React.useMemo(function()
		return Cryo.List.map(props.options, function(option)
			return {
				text = localization[option.value] or "",
				key = option.value,
			}
		end)
	end, { props.options, localization })

	local onChange = React.useCallback(function(key)
		props.setDropdownError(false)
		props.onSelectedAbuseType(key)
		if props.setDescription then
			props.setDescription(localization2[key] or "")
		end
	end, { props.setDropdownError, props.onSelectedAbuseType })

	return React.createElement(DropdownMenu, {
		placeholder = localization.ChooseOne,
		onChange = onChange,
		screenSize = props.screenSize,
		height = UDim.new(0, props.menuItemHeight),
		fixedListHeight = math.min(props.menuItemHeight * #props.options, props.maxHeight),
		errorState = props.isDropdownError,
		showDropShadow = true,
		dropdownMenuListPositionFixed = true,
		cellDatas = cellDatas,
		defaultKey = props.reportCategoryDefaultKey,
		isDisabled = props.isDisabled,
	})
end

return ReasonDropdown