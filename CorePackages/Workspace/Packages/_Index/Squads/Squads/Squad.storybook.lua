local Squads = script:FindFirstAncestor("Squads")

local parent = Squads.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)

UIBlox.init(require(parent.Dev.RobloxAppUIBloxConfig))

local mockLocale = require(parent.Dev.SocialTestHelpers).StoryHelpers.mockLocale

local dependencies = require(Squads.dependencies)
local Cryo = dependencies.Cryo
local Foundation = dependencies.Foundation
local Roact = dependencies.Roact

local AppStyleProvider = UIBlox.App.Style.AppStyleProvider

Roact.setGlobalConfig({
	propValidation = true,
	elementTracing = true,
})

local v = {
	Default = {
		themeName = "Light",
		fontName = "Gotham",
	},
	Light = {
		themeName = "Light",
		fontName = "Gotham",
	},
	Dark = {
		themeName = "Dark",
		fontName = "Gotham",
	},
}

local v2 = { language = "en-us" }

local function useCreateOverlay(p)
	local ref = React.useRef(Instance.new("Frame"))

	if ref.current.Parent ~= p.focus then
		ref.current.Parent = p.focus
	end

	React.useEffect(function()
		ref.current.Size = UDim2.fromScale(1, 1)
		ref.current.BackgroundTransparency = 1

		return function()
			ref.current:Destroy()
		end
	end, {})

	return ref.current
end

return {
	name = "Squads",
	storyRoot = Squads,
	roact = Roact,
	mapDefinition = function(props)
		local joined = Cryo.Dictionary.join(v2, props.controls or {})
		return Cryo.Dictionary.join(props, { controls = joined })
	end,
	mapStory = function(props)
		return function(p)
			local overlayGui = useCreateOverlay(p)

			local style = p and v[p.theme] or v.Default
			return Roact.createElement("Frame", {
				AutomaticSize = Enum.AutomaticSize.XY,
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
			}, {
				Roact.createElement(Foundation.FoundationProvider, {
					device = "Desktop",
					colorMode = style.themeName,
					overlayGui = overlayGui,
				}, {
					Roact.createElement(AppStyleProvider, { style = style }, {
						Child = mockLocale(props, p),
					}),
				}),
			})
		end
	end,
}