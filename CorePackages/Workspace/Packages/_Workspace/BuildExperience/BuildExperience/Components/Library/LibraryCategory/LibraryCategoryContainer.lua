local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local LibraryCategoryView = require(script.Parent.LibraryCategoryView)
local useLibraryCategoryViewModel = require(script.Parent.useLibraryCategoryViewModel)

local function LibraryCategoryContainer(p)
	local libraryCategoryViewModel = useLibraryCategoryViewModel(p)
	return React.createElement(LibraryCategoryView, libraryCategoryViewModel)
end

return LibraryCategoryContainer