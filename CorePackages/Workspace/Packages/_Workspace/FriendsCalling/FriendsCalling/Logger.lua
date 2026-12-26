local FriendsCalling = script:FindFirstAncestor("FriendsCalling")
local parent = FriendsCalling.Parent

local Logger = require(parent.Loggers).Logger

return Logger:new("FriendsCalling")