local BuildExperience = script:FindFirstAncestor("BuildExperience")
local React = require(BuildExperience.Parent.React)

local LibraryDetailView = require(script.Parent.LibraryDetailView)
local useLibraryDetailViewModel = require(script.Parent.useLibraryDetailViewModel)

local function LibraryDetailContainer(p)
	local libraryDetailViewModel = useLibraryDetailViewModel(p)
	return React.createElement(LibraryDetailView, libraryDetailViewModel)
end

return LibraryDetailContainer