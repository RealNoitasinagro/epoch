#! /bin/bash

dart format lib
dart format test
dart format tools
git checkout lib/time_zone_search/generated/
