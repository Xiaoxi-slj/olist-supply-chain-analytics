$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
$targetDirectory = Join-Path $projectRoot "data\raw"
$baseUrl = "https://raw.githubusercontent.com/olist/work-at-olist-data/master/datasets"

$files = @(
    "olist_customers_dataset.csv",
    "olist_sellers_dataset.csv",
    "olist_products_dataset.csv",
    "product_category_name_translation.csv",
    "olist_orders_dataset.csv",
    "olist_order_items_dataset.csv"
)

New-Item -ItemType Directory -Force -Path $targetDirectory | Out-Null

foreach ($file in $files) {
    $destination = Join-Path $targetDirectory $file
    Write-Host "Downloading $file ..."
    Invoke-WebRequest -Uri "$baseUrl/$file" -OutFile $destination
}

Write-Host "Done. Six project files are in $targetDirectory"

