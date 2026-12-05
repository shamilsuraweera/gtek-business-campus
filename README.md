# GBC LMS

AL practice project: a small learning management system for Business Central.

## Run the tests

    dotnet tool install --global MSDyn365BC.AL.Runner --prerelease
    al-runner test ./app ./test

The first run downloads Microsoft's apps and demo data. AL Runner does not publish
the app or render pages and layouts, so check those on a real Business Central environment.

## Real Business Central check

The `BC container CI` GitHub Actions workflow publishes the app to a Business Central
container on a Windows runner and runs the tests. It runs on pushes to `dev`.
Download the `bc-results` artifact from the run for the test results.
Screenshots of the LMS pages are experimental and off by default. To try them, run the
workflow manually with the screenshots box ticked, or put `[screenshots]` in a commit message.
