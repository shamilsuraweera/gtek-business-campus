# GBC LMS

AL practice project: a small learning management system for Business Central.

## Run the tests

    dotnet tool install --global MSDyn365BC.AL.Runner --prerelease
    al-runner test ./app ./test

The first run downloads Microsoft's apps and demo data. AL Runner does not publish
the app or render pages and layouts, so check those on a real Business Central environment.
