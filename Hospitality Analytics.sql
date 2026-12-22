CREATE DATABASE hospitality_analytics;

USE hospitality_analytics;

SHOW TABLES;


#-------COUNTING ROWS IN TABLES------
SELECT COUNT(*) AS total_hotels
FROM dim_hotels;

SELECT COUNT(*) AS total_rooms
FROM dim_rooms;

SELECT COUNT(*) AS total_dates
FROM dim_date;

SELECT COUNT(*) AS total_aggregated_records
FROM fact_aggregated_bookings;

SELECT COUNT(*) AS total_bookings
FROM fact_bookings;


#----------Date Format Conversion---------
SELECT check_in_date
FROM fact_bookings
LIMIT 10;

SELECT
    STR_TO_DATE(check_in_date, '%d-%m-%Y') AS formatted_date
FROM fact_bookings;

#factbookings joins
SELECT
    f.booking_id,
    f.property_id,
    h.property_name,
    h.city,
    h.category AS hotel_category,
    f.booking_date,
    f.check_in_date,
    f.checkout_date,
    d.day_type,
    f.no_guests,
    f.room_category,
    r.room_class,
    f.booking_platform,
    f.ratings_given,
    f.booking_status,
    f.revenue_generated,
    f.revenue_realized
FROM fact_bookings AS f
left JOIN dim_hotels AS h
    ON f.property_id = h.property_id
left JOIN dim_rooms AS r
    ON f.room_category = r.room_id
LEFT JOIN dim_date AS d
ON STR_TO_DATE(f.check_in_date, '%d-%m-%Y')
   = STR_TO_DATE(d.date, '%d-%b-%y');
   
   #fact_aggregated bookings joins
SELECT
    a.property_id,
    h.property_name,
    h.city,
    a.check_in_date,
    d.day_type,
    a.room_category,
    r.room_class,
    a.successful_bookings,
    a.capacity
FROM fact_aggregated_bookings AS a
left JOIN dim_hotels AS h
    ON a.property_id = h.property_id
left JOIN dim_rooms AS r
    ON a.room_category = r.room_id
left JOIN dim_date AS d
    ON a.check_in_date = d.date;
   
   
#Calculate ADR Based on Checked-out bookings
SELECT
    ROUND(
        SUM(
            CASE
                WHEN booking_status = 'Checked Out'
                THEN revenue_realized
                ELSE 0
            END
        ) /
        NULLIF(
            SUM(
                CASE
                    WHEN booking_status = 'Checked Out'
                    THEN 1 ELSE 0
                END
            ),
            0
        ),
        2
    ) AS adr_checked_out
FROM fact_bookings;


#Join operations
#Hotel Names with Booking Details
SELECT
    fb.booking_id,
    fb.property_id,
    dh.property_name,
    dh.city,
    fb.booking_status
FROM fact_bookings AS fb
INNER JOIN dim_hotels AS dh
    ON fb.property_id = dh.property_id
LIMIT 20;

#Hotel Revenue Details
SELECT
    fb.booking_id,
    dh.property_name,
    dh.city,
    fb.revenue_generated,
    fb.revenue_realized
FROM fact_bookings AS fb
INNER JOIN dim_hotels AS dh
    ON fb.property_id = dh.property_id
LIMIT 20;


#Booking Details with Room class
SELECT
    fb.booking_id,
    dr.room_class,
    fb.revenue_generated,
    fb.revenue_realized
FROM fact_bookings AS fb
INNER JOIN dim_rooms AS dr
    ON fb.room_category = dr.room_id
LIMIT 20;

#Hotel,Room and Revenue Analysis
SELECT
    dh.property_name,
    dh.city,
    dr.room_class,
    SUM(fb.revenue_realized) AS total_revenue
FROM fact_bookings AS fb
INNER JOIN dim_hotels AS dh
    ON fb.property_id = dh.property_id
INNER JOIN dim_rooms AS dr
    ON fb.room_category = dr.room_id
GROUP BY
    dh.property_id,
    dh.property_name,
    dh.city,
    dr.room_id,
    dr.room_class
ORDER BY total_revenue DESC;


#------Revenue Analysis------
#Total Revenue Generated
SELECT
    SUM(revenue_generated) AS total_revenue_generated
FROM fact_bookings;

#Total Revenue Realized
SELECT
    SUM(revenue_realized) AS total_revenue_realized
FROM fact_bookings;

#Total Bookings
SELECT
    COUNT(*) AS total_bookings
FROM fact_bookings;

#Total Checked-Out Bookings
SELECT
    COUNT(*) AS total_checked_out
FROM fact_bookings
WHERE booking_status = 'Checked Out';

#Total Cancelled bookings
SELECT
    COUNT(*) AS total_checked_out
FROM fact_bookings
WHERE booking_status = 'Checked Out';

#Total No-Show Bookings
SELECT
    COUNT(*) AS total_no_show
FROM fact_bookings
WHERE booking_status = 'No Show';

#Booking Status Distribution
SELECT
    booking_status,
    COUNT(*) AS total_bookings
FROM fact_bookings
GROUP BY booking_status
ORDER BY total_bookings DESC;

#Booking Status Percentage
SELECT
    booking_status,
    COUNT(*) AS total_bookings,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM fact_bookings),
        2
    ) AS booking_percentage
FROM fact_bookings
GROUP BY booking_status;


#-------Hotel-wise Revenue Analysis---------
#Revenue by Hotel
SELECT
    dh.property_name,
    SUM(fb.revenue_generated) AS total_generated_revenue,
    SUM(fb.revenue_realized) AS total_realized_revenue
FROM fact_bookings AS fb
INNER JOIN dim_hotels AS dh
    ON fb.property_id = dh.property_id
GROUP BY dh.property_id, dh.property_name
ORDER BY total_realized_revenue DESC;

#Revenue by City
SELECT
    dh.city,
    SUM(fb.revenue_realized) AS total_revenue
FROM fact_bookings AS fb
INNER JOIN dim_hotels AS dh
    ON fb.property_id = dh.property_id
GROUP BY dh.city
ORDER BY total_revenue DESC;

#Revenue by Hotel Category
SELECT
    dh.category,
    SUM(fb.revenue_realized) AS total_revenue
FROM fact_bookings AS fb
INNER JOIN dim_hotels AS dh
    ON fb.property_id = dh.property_id
GROUP BY dh.category
ORDER BY total_revenue DESC;

#Revenue Leakage
SELECT
    SUM(revenue_generated) AS total_generated,
    SUM(revenue_realized) AS total_realized,
    SUM(revenue_generated) -
    SUM(revenue_realized) AS revenue_difference
FROM fact_bookings;

#------Room Category Analysis-----
#Revenue by Room class
SELECT
    dr.room_class,
    COUNT(fb.booking_id) AS total_bookings,
    SUM(fb.revenue_realized) AS total_revenue
FROM fact_bookings AS fb
INNER JOIN dim_rooms AS dr
    ON fb.room_category = dr.room_id
GROUP BY dr.room_class
ORDER BY total_revenue DESC;

#Booking Category by Room Category
SELECT
    room_category,
    COUNT(*) AS total_bookings
FROM fact_bookings
GROUP BY room_category
ORDER BY total_bookings DESC;

#-------Booking Platform Analysis-------
#Bookings by Platform
SELECT
    booking_platform,
    COUNT(*) AS total_bookings
FROM fact_bookings
GROUP BY booking_platform
ORDER BY total_bookings DESC;

#Revenue by Platform
SELECT
    booking_platform,
    COUNT(*) AS total_bookings,
    SUM(revenue_realized) AS total_revenue
FROM fact_bookings
GROUP BY booking_platform
ORDER BY total_revenue DESC;


#Booking Percentage by Platform
SELECT
    booking_platform,
    COUNT(*) AS total_bookings,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM fact_bookings),
        2
    ) AS booking_percentage
FROM fact_bookings
GROUP BY booking_platform
ORDER BY booking_percentage DESC;

#-------Cancellation Analysis-------
#Cancellation Count
SELECT
    COUNT(*) AS cancelled_bookings
FROM fact_bookings
WHERE booking_status = 'Cancelled';


#Hotel-Wise Cancellation Analysis
SELECT
    dh.property_name,
    COUNT(*) AS cancelled_bookings
FROM fact_bookings AS fb
INNER JOIN dim_hotels AS dh
    ON fb.property_id = dh.property_id
WHERE fb.booking_status = 'Cancelled'
GROUP BY dh.property_id, dh.property_name
ORDER BY cancelled_bookings DESC;

#Cancellation Percentage
SELECT
    COUNT(*) AS cancelled_bookings,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM fact_bookings),
        2
    ) AS cancellation_percentage
FROM fact_bookings
WHERE booking_status = 'Cancelled';


#-------Customer Rating analysis---------
#Average Customer Rating
SELECT
    ROUND(AVG(ratings_given), 2) AS average_rating
FROM fact_bookings;

#Hotel-wise Average Rating
SELECT
    dh.property_name,
    ROUND(AVG(fb.ratings_given), 2) AS average_rating
FROM fact_bookings AS fb
INNER JOIN dim_hotels AS dh
    ON fb.property_id = dh.property_id
GROUP BY dh.property_id, dh.property_name
ORDER BY average_rating DESC;

#--------Occupancy Analysis----------
#Total Capacity and Successfull Bookings
SELECT
    SUM(capacity) AS total_capacity,
    SUM(successful_bookings) AS total_successful_bookings
FROM fact_aggregated_bookings;

#Overall Occupancy Percentage
SELECT
    SUM(successful_bookings) AS total_successful_bookings,
    SUM(capacity) AS total_capacity,
    ROUND(
        SUM(successful_bookings) * 100.0 /
        NULLIF(SUM(capacity), 0),
        2
    ) AS occupancy_percentage
FROM fact_aggregated_bookings;

#Occupancy by Room Category
SELECT
    dr.room_class,
    SUM(fab.successful_bookings) AS total_bookings,
    SUM(fab.capacity) AS total_capacity,
    ROUND(
        SUM(fab.successful_bookings) * 100.0 /
        NULLIF(SUM(fab.capacity), 0),
        2
    ) AS occupancy_percentage
FROM fact_aggregated_bookings AS fab
INNER JOIN dim_rooms AS dr
    ON fab.room_category = dr.room_id
GROUP BY dr.room_class
ORDER BY occupancy_percentage DESC;

#Hotel-Wise Occupancy
SELECT
    dh.property_name,
    SUM(fab.successful_bookings) AS total_bookings,
    SUM(fab.capacity) AS total_capacity,
    ROUND(
        SUM(fab.successful_bookings) * 100.0 /
        NULLIF(SUM(fab.capacity), 0),
        2
    ) AS occupancy_percentage
FROM fact_aggregated_bookings AS fab
INNER JOIN dim_hotels AS dh
    ON fab.property_id = dh.property_id
GROUP BY
    dh.property_id,
    dh.property_name
ORDER BY occupancy_percentage DESC;


#---------Weekday vs weekend Analysis-----------
#Successful Bookings by Day Type
SELECT
    dd.day_type,
    SUM(fab.successful_bookings) AS total_successful_bookings,
    SUM(fab.capacity) AS total_capacity,
    ROUND(
        SUM(fab.successful_bookings) * 100.0 /
        NULLIF(SUM(fab.capacity), 0),
        2
    ) AS occupancy_percentage
FROM fact_aggregated_bookings AS fab
INNER JOIN dim_date AS dd
    ON fab.check_in_date = dd.date
GROUP BY dd.day_type;

#---------Monthly Revenue Analysis-------
#Revenue by Month
SELECT
    STR_TO_DATE(check_in_date, '%Y-%m-%d') AS booking_month,
    SUM(revenue_realized) AS total_revenue
FROM fact_bookings
GROUP BY STR_TO_DATE(check_in_date, '%Y-%m-%d')
ORDER BY booking_month;


#---------TOP 5 Hotels by Revenue-------
SELECT
    dh.property_name,
    SUM(fb.revenue_realized) AS total_revenue
FROM fact_bookings AS fb
INNER JOIN dim_hotels AS dh
    ON fb.property_id = dh.property_id
GROUP BY dh.property_id, dh.property_name
ORDER BY total_revenue DESC
LIMIT 5;

#--------City-Wise Booking Count----------
SELECT
    dh.city,
    COUNT(*) AS total_bookings
FROM fact_bookings AS fb
INNER JOIN dim_hotels AS dh
    ON fb.property_id = dh.property_id
GROUP BY dh.city
ORDER BY total_bookings DESC;

#---------Average Revenue per Booking---------
SELECT
    ROUND(AVG(revenue_realized), 2) AS average_revenue_per_booking
FROM fact_bookings;

#------Revenue by City and Hotel Category------
SELECT
    dh.city,
    dh.category,
    SUM(fb.revenue_realized) AS total_revenue
FROM fact_bookings AS fb
INNER JOIN dim_hotels AS dh
    ON fb.property_id = dh.property_id
GROUP BY dh.city, dh.category
ORDER BY total_revenue DESC;

































































