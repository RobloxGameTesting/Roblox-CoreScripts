local CorePackages = game:GetService("CorePackages")

local React = require(CorePackages.Packages.React)
local ReactRoblox = require(CorePackages.Packages.ReactRoblox)
local Foundation = require(CorePackages.Packages.Foundation)
local CoreScriptsCommon = require(CorePackages.Workspace.Packages.CoreScriptsCommon)

local parent = script.Parent.Parent
local InExperienceMenuReact = require(parent.InExperienceMenuReact)
local Create = require(CorePackages.Workspace.Packages.AppCommonLib).Create

local SettingsShowSignal = CoreScriptsCommon.SettingsShowSignal
local View = Foundation.View
local Divider = Foundation.Divider
local DividerOrientation = Foundation.Enums.DividerOrientation
local useTokens = Foundation.Hooks.useTokens

local function DividerContainer()
	local tokens = useTokens()
	return React.createElement(View, {
		tag = "auto-xy",
		padding = {
			left = UDim.new(0, 10),
			top = UDim.new(0, tokens.Padding.XSmall),
			bottom = UDim.new(0, tokens.Padding.Large),
		},
	}, {
		Divider = React.createElement(Divider, { orientation = DividerOrientation.Horizontal }),
	})
end

local function renderSettingsDivider(p)
	local frame = Create("Frame")({
		Name = "DividerWrapper",
		Size = UDim2.fromScale(1, 0),
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = p.layoutOrder,
		Parent = p.parent,
	})

	local root
	SettingsShowSignal:connect(function(flag)
		if not flag then
			if root then
				root:unmount()
				root = nil
				frame.Parent = nil
			end
			return
		end

		frame.Parent = p.parent
		root = ReactRoblox.createRoot(frame)
		root:render(React.createElement(InExperienceMenuReact, nil, {
			DividerContainer = React.createElement(DividerContainer),
		}))
	end)

	return frame
end

return renderSettingsDivider