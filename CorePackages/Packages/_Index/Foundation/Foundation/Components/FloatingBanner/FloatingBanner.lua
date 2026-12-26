local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Banner = require(Foundation.Components.Banner)
local Banner2 = require(Foundation.Components.Banner.Banner)
local InternalFloatingElement = require(Foundation.Components.InternalFloatingElement)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)

local BannerSize = require(Foundation.Enums.BannerSize)
local CardDensity = require(Foundation.Enums.CardDensity)
local ElevationLayer = require(Foundation.Enums.ElevationLayer)
local ScreenRegion = require(Foundation.Providers.ScreenRegion.ScreenRegion)
local ScreenRegionKind = require(Foundation.Providers.ScreenRegion.ScreenRegionKind)

local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local v = { testId = "--foundation-floating-banner" }

local function FloatingBanner(p, ref)
	local result = withDefaults(p, v)

	local state, setState = React.useState(false)
	React.useEffect(function()
		if not result.isOpen then
			setState(false)
		end
	end, { result.isOpen })

	local onClose = result.onClose
	local primary = if result.actions then result.actions.primary else nil
	local actions = React.useMemo(function()
		if primary == nil then
			return nil
		end
		return {
			primary = {
				onActivated = function()
					setState(true)
					primary.onActivated()
				end,
			},
		}
	end, { primary })
	local onClose2 = React.useMemo(function()
		if onClose == nil then
			return nil
		end
		return function()
			setState(true)
			onClose()
		end
	end, { onClose })

	return React.createElement(
		InternalFloatingElement,
		withCommonProps(result, {
			isOpen = result.isOpen and not state,
			onCloseComplete = result.onCloseComplete,
			layer = ElevationLayer.Floating,
			queue = { region = ScreenRegion.Bottom, kind = ScreenRegionKind.FloatingBanner },
			ref = ref,
		}),
		{
			Fill = React.createElement(View, {
				LayoutOrder = 1,
				tag = "shadow-overlay-100 size-full-0 auto-y radius-medium bg-surface-200",

				testId = `{result.testId}--fill`,
			}, {
				Banner = React.createElement(Banner, {
					size = BannerSize.Small,
					density = CardDensity.Compact,
					title = result.title,
					description = result.description,
					thumbnail = result.thumbnail,
					actions = actions,
					onClose = onClose2,
					testId = `{result.testId}--banner`,
				}),
			}),
		}
	)
end

return React.memo(React.forwardRef(FloatingBanner))