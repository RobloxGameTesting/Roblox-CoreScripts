local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)
local ReactTestingLibrary = require(parent.Dev.ReactTestingLibrary)
local Foundation = require(parent.Foundation)
local FoundationProvider = Foundation.FoundationProvider

local function renderWithProviders(children)
	return ReactTestingLibrary.render(
		React.createElement(FoundationProvider, { colorMode = "Dark" }, children)
	)
end

return renderWithProviders