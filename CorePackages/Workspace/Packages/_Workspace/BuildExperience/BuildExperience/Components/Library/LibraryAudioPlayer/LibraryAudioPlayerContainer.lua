local BuildExperience = script:FindFirstAncestor("BuildExperience")
local React = require(BuildExperience.Parent.React)
local LibraryAudioPlayerView = require(script.Parent.LibraryAudioPlayerView)
local useLibraryAudioPlayerViewModel = require(script.Parent.useLibraryAudioPlayerViewModel)

local function LibraryAudioPlayerContainer(player)
	local libraryAudioPlayerViewModel = useLibraryAudioPlayerViewModel(player)
	return React.createElement(LibraryAudioPlayerView, libraryAudioPlayerViewModel)
end

return LibraryAudioPlayerContainer