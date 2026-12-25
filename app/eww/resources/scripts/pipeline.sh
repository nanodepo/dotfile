#!/usr/bin/env bash
set -euo pipefail

project=nanodepo/labstar

# Один запрос на весь пайплайн. Порядок этапов задаёт GitLab.
query='query($path: ID!) {
  project(fullPath: $path) {
    pipelines(first: 1) {
      nodes {
        iid ref status duration startedAt
        stages(first: 10) {
          nodes {
            name status
            jobs(first: 20) {
              nodes { id name status duration startedAt }
            }
          }
        }
      }
    }
  }
}'

if ! data=$(timeout 4s glab api graphql --hostname gitlab.com -f query="$query" -f path="$project"); then
    echo '{"title":"GitLab","status":"offline","time":"","stages":[]}'
    exit 0
fi

jq -ce --arg project "$project" '
  def elapsed:
    (.duration // (if .status == "RUNNING" and .startedAt then
      now - (.startedAt | sub("\\.[0-9]+Z$"; "Z") | fromdateiso8601)
    else null end)) as $seconds
    | if $seconds == null then ""
      else ($seconds | floor | if . < 0 then 0 else . end)
        | "\((. / 60) | floor):\((100 + . % 60) | tostring | .[1:])"
      end;

  def state:
    (.status | ascii_downcase) as $s
    | {status: $s, mark: ({
        success: "✓", failed: "✗", running: "▶", pending: "◷",
        manual: "Ⅱ", skipped: "–", canceled: "⊘"
      }[$s] // "○")};

  if .errors or .data.project == null then
    {title:"GitLab", status:"offline", time:"", stages:[]}
  elif .data.project.pipelines.nodes == [] then
    {title:$project, status:"empty", time:"", stages:[]}
  else
    .data.project.pipelines.nodes[0]
    | {title:"\($project | split("/") | last) #\(.iid) · \(.ref)",
       status:(.status | ascii_downcase), time:elapsed,
       stages:[.stages.nodes[] | state + {name, jobs:[
         .jobs.nodes[] | state + {name, time:elapsed,
           url:"https://gitlab.com/\($project)/-/jobs/\(.id | split("/") | last | tonumber)"}
       ]}]}
  end
' <<< "$data"
