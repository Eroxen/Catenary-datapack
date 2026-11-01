import eroxified2:item as eroxified2_item
import eroxified2:playerid as eroxified2_playerid
from eroxified2:core import revoke_on_join

from colorsys import hsv_to_rgb
from nbtlib import Double
from catenary:utils import Translations
from catenary:flop import Eroxifloat

PATH = ~/placed

advancement PATH revoke_on_join({
  "criteria": {
    "requirement": {
      "trigger": "minecraft:item_used_on_block",
      "conditions": {
        "location": {
          "type": "minecraft:match_tool",
          "predicate": {
            "items": "minecraft:firework_rocket",
            "predicates": {
              "minecraft:custom_data": {
                "catenary": {
                  "detect": true
                }
              }
            }
          }
        }
      }
    }
  },
  "rewards": {
    "function": PATH
  }
})

function PATH:
  advancement revoke @s only PATH
  tag @s add catenary.rocket_user
  execute as @e[type=minecraft:firework_rocket,distance=..16,nbt={FireworksItem:{components:{"minecraft:custom_data":{catenary:{detect:true}}}}}] at @s if function ~/../match_origin run function ~/../placed_on_rocket
  tag @s remove catenary.rocket_user

function ~/click_end_point:
  scoreboard players set #rocket.used_item catenary.calc 0
  data modify storage catenary:calc rocket.entity_data set from entity @s {}
  pos = Eroxifloat("catenary.calc", "#internal.temp1").from_storage("catenary:calc", "rocket.entity_data.Pos[1]")
  offset = Eroxifloat("catenary.calc", "#internal.temp2").immediate(0.15)
  pos += offset
  pos.to_storage("catenary:calc", "rocket.entity_data.Pos[1]")
  execute on target run data modify storage catenary:calc rocket.item set from entity @s SelectedItem
  execute on target run function ~/../placed_on_player

function ~/place_catenary:
  playsound minecraft:item.lead.tied block @s ~ ~ ~
  data modify storage catenary:calc catenary.summon set value {}
  data modify storage catenary:calc catenary.summon.pos1 set from storage catenary:calc rocket.player_storage.loaded.selected_pos
  data modify storage catenary:calc catenary.summon.pos2 set from storage catenary:calc rocket.entity_data.Pos
  data modify storage catenary:calc catenary.summon.settings set from storage catenary:calc rocket.item.components."minecraft:custom_data".catenary.settings
  function catenary:catenary/summon
  scoreboard players add @s catenary.stats.catenaries_placed 1


function ~/match_origin:
  execute on origin if entity @s[tag=catenary.rocket_user] run return 1
  return fail

function ~/reimburse:
  $execute if predicate catenary:survival_or_adventure unless items entity @s weapon.mainhand * run return run loot replace entity @s weapon.mainhand loot {"pools":[{"rolls":1,"entries":[{"type":"minecraft:item","name": "$(id)","modifier":[{"type":"minecraft:set_components","components":$(components)}]}]}]}
  $execute if predicate catenary:survival_or_adventure run loot give @s loot {"pools":[{"rolls":1,"entries":[{"type":"minecraft:item","name": "$(id)","modifier":[{"type":"minecraft:set_components","components":$(components)}]}]}]}

function ~/take_item:
  execute if predicate catenary:survival_or_adventure run function eroxified2:item/api/decrement_mainhand
  
function ~/placed_on_rocket:
  scoreboard players set #rocket.used_item catenary.calc 1
  data modify storage catenary:calc rocket.entity_data set from entity @s {}
  data modify storage catenary:calc rocket.item set from storage catenary:calc rocket.entity_data.FireworksItem

  scoreboard players set #rocket.outdated catenary.calc 0
  execute if data storage catenary:calc rocket.item.components."minecraft:custom_data".catenary.settings.rope.provider.block_state.Name run scoreboard players set #rocket.outdated catenary.calc 1
  execute if data storage catenary:calc rocket.item.components."minecraft:custom_data".catenary.settings.rope.providers[].block_state.Name run scoreboard players set #rocket.outdated catenary.calc 1
  execute if data storage catenary:calc rocket.item.components."minecraft:custom_data".catenary.settings.decorations.provider.block_state.Name run scoreboard players set #rocket.outdated catenary.calc 1
  execute if data storage catenary:calc rocket.item.components."minecraft:custom_data".catenary.settings.decorations.providers[].block_state.Name run scoreboard players set #rocket.outdated catenary.calc 1
  execute if score #rocket.outdated catenary.calc matches 1 run function ~/../datafix_item
  execute on origin run function ~/../placed_on_player
  kill @s

function ~/datafix_item:
  # Changed in 26.3: block_state.Name is now block_state.id, block_state.Properties is now block_state.properties
  data modify storage catenary:calc rocket.datafix set value {}
  data modify storage catenary:calc rocket.datafix.settings set from storage catenary:calc rocket.item.components."minecraft:custom_data".catenary.settings

  # rope
  if data storage catenary:calc rocket.datafix.settings.rope.provider:
    data modify storage catenary:calc rocket.datafix.provider set from storage catenary:calc rocket.datafix.settings.rope.provider
    function ~/fix_provider
    data modify storage catenary:calc rocket.datafix.settings.rope.provider set from storage catenary:calc rocket.datafix.provider
  if data storage catenary:calc rocket.datafix.settings.rope.providers:
    data modify storage catenary:calc rocket.datafix.providers set from storage catenary:calc rocket.datafix.settings.rope.providers
    function ~/fix_providers
    data modify storage catenary:calc rocket.datafix.settings.rope.providers set from storage catenary:calc rocket.datafix.providers

  # decorations
  if data storage catenary:calc rocket.datafix.settings.decorations.provider:
    data modify storage catenary:calc rocket.datafix.provider set from storage catenary:calc rocket.datafix.settings.decorations.provider
    function ~/fix_provider
    data modify storage catenary:calc rocket.datafix.settings.decorations.provider set from storage catenary:calc rocket.datafix.provider
  if data storage catenary:calc rocket.datafix.settings.decorations.providers:
    data modify storage catenary:calc rocket.datafix.providers set from storage catenary:calc rocket.datafix.settings.decorations.providers
    function ~/fix_providers
    data modify storage catenary:calc rocket.datafix.settings.decorations.providers set from storage catenary:calc rocket.datafix.providers

  data modify storage catenary:calc rocket.item.components."minecraft:custom_data".catenary.settings set from storage catenary:calc rocket.datafix.settings

  function ~/fix_provider:
    if data storage catenary:calc rocket.datafix.provider.block_state:
      data modify storage catenary:calc rocket.datafix.provider.block_state.id set from storage catenary:calc rocket.datafix.provider.block_state.Name
      data remove storage catenary:calc rocket.datafix.provider.block_state.Name
      data modify storage catenary:calc rocket.datafix.provider.block_state.properties set from storage catenary:calc rocket.datafix.provider.block_state.Properties
      data remove storage catenary:calc rocket.datafix.provider.block_state.Properties
  
  function ~/fix_providers:
    data modify storage catenary:calc rocket.datafix.temp set from storage catenary:calc rocket.datafix.providers
    data modify storage catenary:calc rocket.datafix.providers set value []
    if data storage catenary:calc rocket.datafix.temp[0] run function ~/loop
    function ~/loop:
      data modify storage catenary:calc rocket.datafix.provider set from storage catenary:calc rocket.datafix.temp[0]
      function ~/../../fix_provider
      data modify storage catenary:calc rocket.datafix.providers append from storage catenary:calc rocket.datafix.provider
      data remove storage catenary:calc rocket.datafix.temp[0]
      if data storage catenary:calc rocket.datafix.temp[0] run function ~/


function ~/placed_on_player:
  function ~/../get_storage
  execute unless data storage catenary:calc rocket.player_storage.loaded.selected_pos run return:
    data modify storage catenary:calc rocket.player_storage.loaded.selected_pos set from storage catenary:calc rocket.entity_data.Pos
    execute if score #rocket.used_item catenary.calc matches 1 run function ~/../reimburse with storage catenary:calc rocket.item
    tag @s add catenary.rocket.has_selected_pos
    function ~/../has_selected_clock
  
  scoreboard players set #rocket.squared_distance catenary.calc 0
  for i in range(3):
    execute store result score #internal.temp.a catenary.calc run data get storage catenary:calc rocket.entity_data.Pos[i] 100
    execute store result score #internal.temp.b catenary.calc run data get storage catenary:calc rocket.player_storage.loaded.selected_pos[i] 100
    scoreboard players operation #internal.temp.a catenary.calc -= #internal.temp.b catenary.calc
    scoreboard players operation #internal.temp.a catenary.calc *= #internal.temp.a catenary.calc
    scoreboard players operation #rocket.squared_distance catenary.calc += #internal.temp.a catenary.calc

  scoreboard players operation #internal.temp.a catenary.calc = min_length catenary.config
  scoreboard players operation #internal.temp.a catenary.calc *= #internal.temp.a catenary.calc
  scoreboard players operation #internal.temp.b catenary.calc = max_length catenary.config
  scoreboard players operation #internal.temp.b catenary.calc *= #internal.temp.b catenary.calc
  execute if score #internal.temp.b catenary.calc matches ..-1 run scoreboard players set #internal.temp.b catenary.calc 2147483647

  execute if score #rocket.squared_distance catenary.calc < #internal.temp.a catenary.calc run tellraw @s Translations.error("rocket.distance_below_min", "These points are too close together.")
  execute if score #rocket.squared_distance catenary.calc > #internal.temp.b catenary.calc run tellraw @s Translations.error("rocket.distance_over_max", "These points are too far apart.")

  execute if score #rocket.squared_distance catenary.calc >= #internal.temp.a catenary.calc if score #rocket.squared_distance catenary.calc <= #internal.temp.b catenary.calc run return:
    execute if score #rocket.used_item catenary.calc matches 0 run function ~/../take_item
    function ~/../place_catenary
    function ~/../deselect
  
  execute if score #rocket.used_item catenary.calc matches 1 run function ~/../reimburse with storage catenary:calc rocket.item
  function ~/../deselect

function ~/deselect:
  function ~/../get_storage
  data remove storage catenary:calc rocket.player_storage.loaded.selected_pos
  tag @s remove catenary.rocket.has_selected_pos


function ~/has_selected_tick:
  function ~/../get_storage
  execute unless data storage catenary:calc rocket.player_storage.loaded.selected_pos run return run function ~/../deselect

  scoreboard players set #raycast.i catenary.calc 50
  execute anchored eyes positioned ^ ^ ^ run function ~/../raycast

function ~/raycast:
  scoreboard players remove #raycast.i catenary.calc 1
  execute if score #raycast.i catenary.calc matches 1.. positioned ^ ^ ^0.1 if block ~ ~ ~ #catenary:raycast run return run function ~/
  execute positioned ^ ^ ^-0.15 run function ~/../raycast_hit

function ~/raycast_hit:
  # on hit pos
  data modify storage catenary:calc internal.temp set value {colour:[1d,0d,0d]}
  execute summon marker:
    data modify storage catenary:calc internal.temp.pos set from entity @s Pos
    kill @s
  data modify storage catenary:calc internal.temp.target set from storage catenary:calc rocket.player_storage.loaded.selected_pos

  scoreboard players set #rocket.squared_distance catenary.calc 0
  for i in range(3):
    execute store result score #internal.temp.a catenary.calc run data get storage catenary:calc internal.temp.pos[i] 100
    execute store result score #internal.temp.b catenary.calc run data get storage catenary:calc rocket.player_storage.loaded.selected_pos[i] 100
    scoreboard players operation #internal.temp.a catenary.calc -= #internal.temp.b catenary.calc
    scoreboard players operation #internal.temp.a catenary.calc *= #internal.temp.a catenary.calc
    scoreboard players operation #rocket.squared_distance catenary.calc += #internal.temp.a catenary.calc
  
  scoreboard players operation #internal.temp.a catenary.calc = max_length catenary.config
  scoreboard players add #internal.temp.a catenary.calc 1600
  scoreboard players operation #internal.temp.a catenary.calc *= #internal.temp.a catenary.calc
  execute if score #internal.temp.a catenary.calc matches ..-1 run scoreboard players set #internal.temp.a catenary.calc 2147483647
  execute if score #rocket.squared_distance catenary.calc > #internal.temp.a catenary.calc run return run function ~/../deselect

  execute unless items entity @s weapon.mainhand minecraft:firework_rocket[minecraft:custom_data~{catenary:{detect:true}}] unless items entity @s weapon.mainhand minecraft:poisonous_potato[minecraft:custom_data~{catenary:{upgrade:true}}] run return fail
  
  scoreboard players operation #internal.temp.a catenary.calc = min_length catenary.config
  scoreboard players operation #internal.temp.a catenary.calc *= #internal.temp.a catenary.calc
  scoreboard players operation #internal.temp.b catenary.calc = max_length catenary.config
  scoreboard players operation #internal.temp.b catenary.calc *= #internal.temp.b catenary.calc
  execute if score #internal.temp.b catenary.calc matches ..-1 run scoreboard players set #internal.temp.b catenary.calc 2147483647

  execute if score #rocket.squared_distance catenary.calc >= #internal.temp.a catenary.calc if score #rocket.squared_distance catenary.calc <= #internal.temp.b catenary.calc:
    execute store result score #rocket.colour catenary.calc run time query gametime
    scoreboard players operation #rocket.colour catenary.calc %= 50 catenary.calc
    for i in range(50):
      c = list(hsv_to_rgb(i/50, 1, 1))
      execute if score #rocket.colour catenary.calc matches i run data modify storage catenary:calc internal.temp.colour set value [Double(c[0]), Double(c[1]), Double(c[2])]

  function ~/../particle with storage catenary:calc internal.temp


function ~/particle:
  $particle minecraft:trail{target:$(target),duration:20,color:$(colour)} ~ ~ ~ 0 0 0 0 1 normal @s

function ~/has_selected_clock:
  execute if entity @a[tag=catenary.rocket.has_selected_pos] run schedule function ~/ 1t replace
  execute as @a[tag=catenary.rocket.has_selected_pos] at @s run function ~/../has_selected_tick


function ~/get_storage:
  execute if score #rocket.storage_player catenary.calc = @s eroxified2.playerid run return fail
  execute if score #rocket.storage_player catenary.calc matches 1..:
    data modify storage catenary:calc internal.temp set value {id:0}
    execute store result storage catenary:calc internal.temp.id int 1 run scoreboard players get #rocket.storage_player catenary.calc
    function ~/../set_storage_macro with storage catenary:calc internal.temp
  data modify storage catenary:calc rocket.player_storage.loaded set value {}
  function eroxified2:playerid/api/get_macro_object
  function ~/../get_storage_macro with storage eroxified2:api playerid.macro
  scoreboard players operation #rocket.storage_player catenary.calc = @s eroxified2.playerid

function ~/get_storage_macro:
  $data modify storage catenary:calc rocket.player_storage.loaded set from storage catenary:calc rocket.player_storage.saved.$(id)

function ~/set_storage_macro:
  $data modify storage catenary:calc rocket.player_storage.saved.$(id) set from storage catenary:calc rocket.player_storage.loaded