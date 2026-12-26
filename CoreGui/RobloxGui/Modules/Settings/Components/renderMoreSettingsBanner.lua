local CorePackages = game:GetService("CorePackages")

local React = require(CorePackages.Packages.React)
local ReactRoblox = require(CorePackages.Packages.ReactRoblox)
local CoreScriptsCommon = require(CorePackages.Workspace.Packages.CoreScriptsCommon)

local parent = script.Parent.Parent
local InExperienceMenuReact = require(parent.InExperienceMenuReact)
local MoreSettingsBanner = require(script.Parent.MoreSettingsBanner)
local Create = require(CorePackages.Workspace.Packages.AppCommonLib).Create
local isPioneerLaunch = require(CorePackages.Workspace.Packages.PioneerUtils).isPioneerLaunch

local SettingsShowSignal = CoreScriptsCommon.SettingsShowSignal

local function renderMoreSettingsBanner(data)
	if not (data.isPioneerLaunch or isPioneerLaunch)() then
		return nil
	end

	local frame = Create("Frame")({
		Name = "MoreSettingsBannerWrapper",
		Size = UDim2.fromScale(1, 0),
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = data.layoutOrder,
		Parent = data.parent,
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

		frame.Parent = data.parent
		root = ReactRoblox.createRoot(frame)
		root:render(React.createElement(InExperienceMenuReact, nil, {
			MoreSettingsBanner = React.createElement(MoreSettingsBanner),
		}))
	end)

	return frame
end

return renderMoreSettingsBanner