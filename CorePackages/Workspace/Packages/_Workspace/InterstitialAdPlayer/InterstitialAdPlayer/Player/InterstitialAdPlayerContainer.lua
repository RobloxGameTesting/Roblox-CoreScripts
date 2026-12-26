local InterstitialAdPlayer = script:FindFirstAncestor("InterstitialAdPlayer")
local parent = InterstitialAdPlayer.Parent

local React = require(parent.React)

local InterstitialAdPlayerView = require(InterstitialAdPlayer.Player.InterstitialAdPlayerView)
local useInterstitialAdPlayerViewModel = require(InterstitialAdPlayer.Player.useInterstitialAdPlayerViewModel)

local function InterstitialAdPlayerContainer(player)
	local interstitialAdPlayerViewModel = useInterstitialAdPlayerViewModel(player)
	return React.createElement(InterstitialAdPlayerView, interstitialAdPlayerViewModel)
end

return InterstitialAdPlayerContainer