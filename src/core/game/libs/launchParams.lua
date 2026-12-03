-- Per-developer testing flags from data/launchParams.json (see game/README.md).

local launchParams = {}

-- Builds exclude data/launchParams.json, so only the Simulator reads it.
if system.getInfo( "environment" ) ~= "simulator" then
	return launchParams
end

----------------------------------------------------------------------------------
-- Libraries, classes, scripts, configs, etc.

local json = require("json")

----------------------------------------------------------------------------------
-- Forward declarations & variables

local defaultJSON = [[
{
	"debugMode": false,
	"cleanLaunch": false,
	"muteGame": false,
	"gotoScene": "game",
	"launchParams": {}
}
]]

----------------------------------------------------------------------------------
-- Private functions

local function createFile( filePath )
	local file, errorMessage = io.open( filePath, "w" )

	if not file then
		print( "WARNING: could not create data/launchParams.json (" .. tostring( errorMessage ) .. ")." )
		return
	end

	file:write( defaultJSON )
	file:close()
end

----------------------------------------------------------------------------------
-- Loading

-- An empty filename returns the folder path without a missing file warning.
local filePath = system.pathForFile( "", system.ResourceDirectory ) .. "/data/launchParams.json"
local fileJSON = defaultJSON

local file = io.open( filePath, "r" )
if file then
	fileJSON = file:read( "*a" )
	file:close()
else
	createFile( filePath )
end

local values, _, errorMessage = json.decode( fileJSON )
if type( values ) ~= "table" then
	print( "WARNING: data/launchParams.json contains invalid JSON (" .. tostring( errorMessage ) .. "). Using default launch parameters." )
	return launchParams
end

-- Each value must have the same type as the key's value in defaultJSON.
local defaults = json.decode( defaultJSON )

for key, value in pairs( values ) do
	local expectedType = type( defaults[key] )

	if expectedType == "nil" then
		print( "WARNING: data/launchParams.json contains an unknown key: \"" .. key .. "\"." )
	elseif type( value ) ~= expectedType then
		print( "WARNING: data/launchParams.json key \"" .. key .. "\" should be a " .. expectedType .. ", got " .. type( value ) .. ". Ignoring it." )
	else
		launchParams[key] = value
	end
end

----------------------------------------------------------------------------------

return launchParams
