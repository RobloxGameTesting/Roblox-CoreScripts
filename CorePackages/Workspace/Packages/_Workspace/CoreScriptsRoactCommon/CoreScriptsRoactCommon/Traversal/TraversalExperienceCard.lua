local CoreScriptsRoactCommon = script:FindFirstAncestor("CoreScriptsRoactCommon")
local parent = CoreScriptsRoactCommon.Parent

local Foundation = require(parent.Foundation)
local Impressions = require(parent.Impressions)
local Localization = require(parent.Localization)
local React = require(parent.React)

local View = Foundation.View
local Text = Foundation.Text
local Image = Foundation.Image
local ImpressionsTagUtility = Impressions.ImpressionsTagUtility
local useLocalization = Localization.Hooks.useLocalization

local function TraversalExperienceCard(props, callback)
	local tokens = Foundation.Hooks.useTokens()

	local foreground = tokens.Color.ActionStandard.Foreground
	local size_2500 = tokens.Size.Size_2500
	local size = if typeof(props.width) == "table"
		then props.width:map(function(value: number?)
			return UDim2.fromOffset(value or size_2500, 0)
		end)
		else UDim2.fromOffset(props.width or size_2500, 0)

	local localization
	if props.rating then
		localization = useLocalization({
			ratingText = {
				"Feature.GameDetails.RatingPercentOnly",
				percentRating = props.rating,
			},
		})
	end

	local ref = React.useRef(nil)
	local ref2 = React.useCallback(function(current)
		ref.current = current
		if typeof(callback) == "function" then
			callback(current)
		elseif typeof(callback) == "table" then
			callback.current = current
		end
	end, {})

	React.useEffect(function()
		if not ref.current or not props.impressionTag or not props.impressionIndex then
			return
		end

		ImpressionsTagUtility.AddTag(ref, props.impressionTag, props.impressionIndex)
		return function()
			ImpressionsTagUtility.RemoveTag(ref, props.impressionTag, props.impressionIndex)
		end
	end, { props.impressionTag, props.impressionIndex })

	return React.createElement(View, {
		tag = "auto-y align-x-center align-y-top col radius-medium",
		Size = size,
		onActivated = props.onActivated,

		ref = ref2,
	}, {
		PlaceIcon = if props.image
			then React.createElement(Image, {
				Image = props.image,
				tag = "size-full-full radius-medium aspect-1-1",
				style = foreground,
			})
			else nil,

		Text = React.createElement(View, {
			tag = "size-full-0 auto-y col gap-xsmall padding-y-medium",
			textStyle = foreground,
		}, {
			Name = React.createElement(Text, {
				tag = "size-full-0 auto-y text-truncate-split text-title-medium text-align-x-left",
				Text = props.name,
			}),
			Rating = props.rating and React.createElement(Text, {
				tag = "size-full-0 auto-y text-truncate-end text-align-x-left text-body-medium ",
				Text = localization.ratingText,
			}),
		}),
	})
end

return React.memo(React.forwardRef(TraversalExperienceCard))