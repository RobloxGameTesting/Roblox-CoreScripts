local parent = script.Parent
local parent2 = parent.Parent

local React = require(parent2.React)

local GetThemeBackgroundStore = require(parent.Stores.GetThemeBackgroundStore)
local ThemeBackgroundFill = require(parent.ThemeBackgroundFill)
local ThemeBackgroundClippedFill = require(parent.ThemeBackgroundClippedFill)

local function ThemeBackgroundLayer(props)
	local themeBackgroundStore = GetThemeBackgroundStore(false)
	local image = props.image
	local baseColor = props.baseColor

	React.useLayoutEffect(function()
		themeBackgroundStore.setThemeBackground(if image then { image = image, baseColor = baseColor } else nil)
		return function()
			themeBackgroundStore.setThemeBackground(nil)
		end
	end, { themeBackgroundStore, image, baseColor })

	local onPageChanged = React.useCallback(function(guiObject)
		if guiObject then
			themeBackgroundStore.setGeometry({ position = guiObject.AbsolutePosition, size = guiObject.AbsoluteSize })
		end
	end, { themeBackgroundStore })

	local overscan = props.overscan or 0
	local clipRight = props.clipRight
	return React.createElement(React.Fragment, nil, {
		ThemeBackgroundClip = if image and clipRight ~= nil
			then React.createElement(ThemeBackgroundClippedFill, {
				image = image,
				baseColor = baseColor,
				onPageChanged = onPageChanged,
				overscan = overscan,
				clipRight = clipRight,
			})
			else nil,

		ThemeBackground = if image and clipRight == nil
			then React.createElement(ThemeBackgroundFill, {
				image = image,
				baseColor = baseColor,
				onPageChanged = onPageChanged,
				Position = UDim2.fromOffset(-overscan, -overscan),
				Size = UDim2.new(1, overscan * 2, 1, overscan * 2),
			})
			else nil,

		Content = React.createElement(React.Fragment, nil, props.children),
	})
end

return ThemeBackgroundLayer