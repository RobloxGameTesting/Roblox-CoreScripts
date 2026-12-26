local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local React = require(parent5.React)

local StatGroup = require(parent3.Indicator.StatGroup)
local FooterFrame = require(parent.FooterFrame)

local function SocialProofFooter(props)
	return React.createElement(FooterFrame, props, {
		Stats = React.createElement(StatGroup, {
			ratingText = props.ratingText,
			playingText = props.playingText,
		}),
	})
end

return SocialProofFooter