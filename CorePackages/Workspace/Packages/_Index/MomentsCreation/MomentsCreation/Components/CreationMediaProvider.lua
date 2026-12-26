local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local MomentsCommon = require(parent.MomentsCommon)

local enableAudioPlaybackInApp = require(parent.MediaPlayback).enableAudioPlaybackInApp

local feedPlaybackSuspension = MomentsCommon.Media.feedPlaybackSuspension

local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)

local function CreationMediaProvider(props)
	React.useEffect(function()
		enableAudioPlaybackInApp()
	end, {})

	React.useEffect(function()
		feedPlaybackSuspension.setSuspended(true)
		return function()
			feedPlaybackSuspension.setSuspended(false)
		end
	end, {})

	return React.createElement(React.Fragment, nil, props.children)
end

return CreationMediaProvider