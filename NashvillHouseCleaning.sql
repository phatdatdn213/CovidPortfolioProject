/* CLEANING DATA IN SQL QUERIES */

SELECT *
FROM PortfolioProject..NashvilleHousingData


-- Standardize Date Format

SELECT SaleDate, TRY_CONVERT(date, SaleDate)
FROM PortfolioProject..NashvilleHousingData

UPDATE PortfolioProject..NashvilleHousingData
SET SaleDate = TRY_CONVERT(date, SaleDate)


-- Populate Property Address Data

SELECT *
FROM PortfolioProject..NashvilleHousingData
ORDER BY ParcelID

SELECT a.ParcelID, a.PropertyAddress, b.ParcelID, b.PropertyAddress, ISNULL(a.PropertyAddress, b.PropertyAddress)
--Join the table by itself
FROM PortfolioProject..NashvilleHousingData a
JOIN PortfolioProject..NashvilleHousingData b
    ON a.ParcelID = b.ParcelID
    AND a.UniqueID <> b.UniqueID
WHERE a.PropertyAddress IS NULL

UPDATE a
SET PropertyAddress = ISNULL(a.PropertyAddress, b.PropertyAddress)
FROM PortfolioProject..NashvilleHousingData a
JOIN PortfolioProject..NashvilleHousingData b
    ON a.ParcelID = b.ParcelID
    AND a.UniqueID <> b.UniqueID
WHERE a.PropertyAddress IS NULL


-- Breaking out Address into Individual Column (Address, City, State)

SELECT PropertyAddress
FROM PortfolioProject..NashvilleHousingData

SELECT 
    SUBSTRING(
        PropertyAddress, 
        1,
        -- In case CharIndex can not find ",", it will return 0
        CASE
            WHEN CHARINDEX(',', PropertyAddress) > 0
            THEN CHARINDEX(',', PropertyAddress) - 1
            ELSE LEN(PropertyAddress)
        END    
        ) 
    AS Address,
    SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) + 1, LEN(PropertyAddress)) AS City
FROM PortfolioProject..NashvilleHousingData

ALTER TABLE PortfolioProject..NashvilleHousingData
ADD PropertySplitAddress NVARCHAR(255)

UPDATE PortfolioProject..NashvilleHousingData
SET PropertySplitAddress = (
    SUBSTRING(
        PropertyAddress, 
        1,
        -- In case CharIndex can not find ",", it will return 0
        CASE
            WHEN CHARINDEX(',', PropertyAddress) > 0
            THEN CHARINDEX(',', PropertyAddress) - 1
            ELSE LEN(PropertyAddress)
        END    
        )    
    )

ALTER TABLE PortfolioProject..NashvilleHousingData
ADD PropertySplitCity NVARCHAR(255)

UPDATE PortfolioProject..NashvilleHousingData
SET PropertySplitCity = (SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) + 1, LEN(PropertyAddress)))

SELECT *
FROM PortfolioProject..NashvilleHousingData

ALTER TABLE PortfolioProject..NashvilleHousingData
ADD OwnerSplitAddress NVARCHAR(255)

UPDATE PortfolioProject..NashvilleHousingData
SET OwnerSplitAddress = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 3)

ALTER TABLE PortfolioProject..NashvilleHousingData
ADD OwnerSplitCity NVARCHAR(255)

UPDATE PortfolioProject..NashvilleHousingData
SET OwnerSplitCity = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 2)

ALTER TABLE PortfolioProject..NashvilleHousingData
ADD OwnerSplitState NVARCHAR(255)

UPDATE PortfolioProject..NashvilleHousingData
SET OwnerSplitState = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 1)

SELECT *
FROM PortfolioProject..NashvilleHousingData


-- Change Y and N in "Sold As Vacant" to Yes and No

SELECT DISTINCT(SoldAsVacant),  COUNT(SoldAsVacant)
FROM PortfolioProject..NashvilleHousingData
GROUP BY SoldAsVacant
ORDER BY 2

SELECT SoldAsVacant,
    CASE
        WHEN SoldAsVacant = 'Y' THEN 'Yes'
        WHEN SoldAsVacant = 'N' THEN 'No'
        ELSE SoldAsVacant
    END
FROM PortfolioProject..NashvilleHousingData

UPDATE PortfolioProject..NashvilleHousingData
SET SoldAsVacant = CASE
        WHEN SoldAsVacant = 'Y' THEN 'Yes'
        WHEN SoldAsVacant = 'N' THEN 'No'
        ELSE SoldAsVacant
    END


-- Remove Duplicate

WITH RowNumCTE AS
(SELECT *, -- Check duplicate
    ROW_NUMBER() OVER (
        PARTITION BY ParcelID,
            PropertyAddress,
            SalePrice,
            SaleDate,
            LegalReference
            ORDER BY UniqueID
    ) row_num
FROM PortfolioProject..NashvilleHousingData)
DELETE
FROM RowNumCTE
WHERE row_num > 1


-- Delete Unused Columns

SELECT *
FROM PortfolioProject..NashvilleHousingData

ALTER TABLE PortfolioProject..NashvilleHousingData
DROP COLUMN OwnerAddress, TaxDistrict, PropertyAddress

ALTER TABLE PortfolioProject..NashvilleHousingData
DROP COLUMN SaleDate