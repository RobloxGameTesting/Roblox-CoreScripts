local CoreGui = game:GetService("CoreGui")

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Modules = RobloxGui:WaitForChild("Modules")
local Settings = Modules:WaitForChild("Settings")
local Pages = Settings:WaitForChild("Pages")
return require(Pages:WaitForChild("ReportAbuseMenuContainerPage"))