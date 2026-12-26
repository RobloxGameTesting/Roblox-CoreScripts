local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local LibraryBrowserView = require(script.Parent.LibraryBrowserView)
local useLibraryBrowserViewModel = require(script.Parent.useLibraryBrowserViewModel)

local function LibraryBrowserContainer(p)
	local libraryBrowserViewModel = useLibraryBrowserViewModel(p)
	return React.createElement(LibraryBrowserView, libraryBrowserViewModel)
end

return LibraryBrowserContainer