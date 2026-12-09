#!/bin/bash
curl -s --max-time 3 "https://wttr.in/Moga?format=%c+%t" || echo ""
