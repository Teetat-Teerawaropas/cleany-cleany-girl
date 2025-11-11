// ===== CONFIGURATION =====
// Replace with your Google Sheet ID (get it from the URL: https://docs.google.com/spreadsheets/d/YOUR_SHEET_ID/edit)
const SHEET_ID = '1tpu4b_Fwqqwu2mU4TayKTFY22ocCDSR-9cP4FPm7bNs'; // Your actual Sheet ID
const SHEET_NAME = 'Bookings';

function doPost(e) {
  try {
    const data = JSON.parse(e.postData.contents);
    
    if (data.action === 'sendBookingConfirmation') {
      return sendBookingConfirmation(data);
    } else if (data.action === 'sendCleanerAssignment') {
      return sendCleanerAssignment(data);
    }
    
    return ContentService.createTextOutput(JSON.stringify({
      status: 'error',
      message: 'Unknown action'
    })).setMimeType(ContentService.MimeType.JSON);
    
  } catch (error) {
    return ContentService.createTextOutput(JSON.stringify({
      status: 'error',
      message: error.toString()
    })).setMimeType(ContentService.MimeType.JSON);
  }
}

function sendBookingConfirmation(data) {
  try {
    Logger.log('=== Sending Booking Confirmation ===');
    Logger.log('Email to: ' + data.to);
    Logger.log('Booking ID: ' + data.bookingId);
    
    // Send email
    const subject = 'Cleany Cleany House - Booking Confirmation';
    const htmlBody = `
      <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
        <h2 style="color: #8B7355;">Booking Confirmed!</h2>
        <p>Dear ${data.bookerName},</p>
        <p>Your cleaning service has been booked successfully.</p>
        
        <div style="background: #F5F1E8; padding: 20px; border-radius: 10px; margin: 20px 0;">
          <h3 style="color: #B8956A; margin-top: 0;">Booking Details</h3>
          <p><strong>Booking ID:</strong> ${data.bookingId || 'N/A'}</p>
          <p><strong>Date & Time:</strong> ${data.dateTime}, ${data.timeSlot}</p>
          <p><strong>Address:</strong> ${data.address}</p>
          <p><strong>Cleaner Preference:</strong> ${data.cleanerPreference}</p>
          <p><strong>Total Price:</strong> ${data.totalPrice} Baht</p>
          <p><strong>Payment Receipt:</strong> ${data.hasReceipt ? 'Uploaded ✓' : 'Not uploaded'}</p>
        </div>
        
        <p>We will assign a cleaner to your booking shortly and notify you via email.</p>
        <p>Thank you for choosing Cleany Cleany House!</p>
        
        <hr style="border: none; border-top: 1px solid #D4C4A8; margin: 30px 0;">
        <p style="color: #8B7355; font-size: 12px;">
          Cleany Cleany House<br>
          Mae Fah Luang University Area<br>
          Clean home, simple booking, fixed price.
        </p>
      </div>
    `;
    
    GmailApp.sendEmail(data.to, subject, '', {
      htmlBody: htmlBody
    });
    
    Logger.log('Email sent successfully');
    
    // Save to Google Sheet
    Logger.log('Saving booking to Google Sheet...');
    saveBookingToSheet(data);
    
    return ContentService.createTextOutput(JSON.stringify({
      status: 'success',
      message: 'Email sent and booking saved to sheet'
    })).setMimeType(ContentService.MimeType.JSON);
    
  } catch (error) {
    Logger.log('ERROR in sendBookingConfirmation: ' + error.toString());
    return ContentService.createTextOutput(JSON.stringify({
      status: 'error',
      message: error.toString()
    })).setMimeType(ContentService.MimeType.JSON);
  }
}

function sendCleanerAssignment(data) {
  try {
    Logger.log('=== Sending Cleaner Assignment ===');
    Logger.log('Email to: ' + data.to);
    Logger.log('Booking ID: ' + data.bookingId);
    Logger.log('Cleaner: ' + data.cleanerName);
    
    // Send email
    const subject = 'Cleany Cleany House - Cleaner Assigned';
    const htmlBody = `
      <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
        <h2 style="color: #8B7355;">Cleaner Assigned to Your Booking</h2>
        <p>Dear ${data.bookerName},</p>
        <p>Great news! We have assigned a professional cleaner to your booking.</p>
        
        <div style="background: #F5F1E8; padding: 20px; border-radius: 10px; margin: 20px 0;">
          <h3 style="color: #B8956A; margin-top: 0;">Assignment Details</h3>
          <p><strong>Assigned Cleaner:</strong> ${data.cleanerName}</p>
          <p><strong>Date & Time:</strong> ${data.dateTime}, ${data.timeSlot}</p>
          <p><strong>Address:</strong> ${data.address}</p>
        </div>
        
        <p>Your cleaner will arrive at the scheduled time. Please ensure someone is available to provide access.</p>
        <p>Thank you for choosing Cleany Cleany House!</p>
        
        <hr style="border: none; border-top: 1px solid #D4C4A8; margin: 30px 0;">
        <p style="color: #8B7355; font-size: 12px;">
          Cleany Cleany House<br>
          Mae Fah Luang University Area<br>
          Clean home, simple booking, fixed price.
        </p>
      </div>
    `;
    
    GmailApp.sendEmail(data.to, subject, '', {
      htmlBody: htmlBody
    });
    
    Logger.log('Email sent successfully');
    
    // Update booking in Google Sheet
    Logger.log('Updating booking in Google Sheet...');
    updateBookingInSheet(data);
    
    return ContentService.createTextOutput(JSON.stringify({
      status: 'success',
      message: 'Email sent and booking updated in sheet'
    })).setMimeType(ContentService.MimeType.JSON);
    
  } catch (error) {
    Logger.log('ERROR in sendCleanerAssignment: ' + error.toString());
    return ContentService.createTextOutput(JSON.stringify({
      status: 'error',
      message: error.toString()
    })).setMimeType(ContentService.MimeType.JSON);
  }
}

// ===== GOOGLE SHEETS FUNCTIONS =====

/**
 * Save a new booking to Google Sheet with professional formatting
 */
function saveBookingToSheet(data) {
  try {
    Logger.log('Opening spreadsheet: ' + SHEET_ID);
    const spreadsheet = SpreadsheetApp.openById(SHEET_ID);
    let sheet = spreadsheet.getSheetByName(SHEET_NAME);
    
    // Create sheet if it doesn't exist
    if (!sheet) {
      Logger.log('Sheet not found, creating new sheet: ' + SHEET_NAME);
      sheet = createBookingSheet(spreadsheet);
    }
    
    // Prepare row data (14 columns)
    const timestamp = new Date();
    const rowData = [
      timestamp,                          // A: Timestamp
      data.bookingId || '',               // B: Booking ID
      data.bookerName || '',              // C: Customer Name
      data.to || '',                      // D: Email
      data.phoneNumber || '',             // E: Phone Number
      data.dateTime || '',                // F: Date
      data.timeSlot || '',                // G: Time Slot
      data.address || '',                 // H: Address
      data.cleanerPreference || '',       // I: Cleaner Preference
      data.totalPrice || '',              // J: Total Price
      'Pending',                          // K: Status (default)
      data.hasReceipt ? 'Uploaded' : 'No', // L: Payment Receipt
      '',                                 // M: Assigned Cleaner (empty initially)
      'New booking via app'               // N: Notes
    ];
    
    Logger.log('Appending row to sheet...');
    sheet.appendRow(rowData);
    
    // Get the row number that was just added
    const lastRow = sheet.getLastRow();
    Logger.log('Row added at position: ' + lastRow);
    
    // Apply formatting to the new row
    const range = sheet.getRange(lastRow, 1, 1, 14);
    
    // Set borders for all cells in the row
    range.setBorder(
      true, true, true, true, true, true,
      '#CCCCCC',
      SpreadsheetApp.BorderStyle.SOLID
    );
    
    // Alternating row background (light gray for even rows, white for odd)
    const bgColor = (lastRow % 2 === 0) ? '#F9F9F9' : '#FFFFFF';
    range.setBackground(bgColor);
    
    // Set row height
    sheet.setRowHeight(lastRow, 35);
    
    // Format specific cells
    // A: Timestamp - Format as date/time
    sheet.getRange(lastRow, 1).setNumberFormat('dd/mm/yyyy hh:mm:ss');
    
    // J: Price - Format as currency, right-aligned, bold
    const priceCell = sheet.getRange(lastRow, 10);
    priceCell.setNumberFormat('฿#,##0');
    priceCell.setHorizontalAlignment('right');
    priceCell.setFontWeight('bold');
    
    // K: Status - Yellow background for "Pending"
    const statusCell = sheet.getRange(lastRow, 11);
    statusCell.setBackground('#FFF3CD');
    statusCell.setFontColor('#856404');
    statusCell.setFontWeight('bold');
    statusCell.setHorizontalAlignment('center');
    
    // L: Receipt - Green for "Uploaded", Red for "No"
    const receiptCell = sheet.getRange(lastRow, 12);
    if (data.hasReceipt) {
      receiptCell.setBackground('#D4EDDA');
      receiptCell.setFontColor('#155724');
    } else {
      receiptCell.setBackground('#F8D7DA');
      receiptCell.setFontColor('#721C24');
    }
    receiptCell.setFontWeight('bold');
    receiptCell.setHorizontalAlignment('center');
    
    Logger.log('Booking saved successfully to Google Sheet!');
    Logger.log('Row number: ' + lastRow);
    
  } catch (error) {
    Logger.log('ERROR in saveBookingToSheet: ' + error.toString());
    throw error;
  }
}

/**
 * Update booking when cleaner is assigned
 */
function updateBookingInSheet(data) {
  try {
    Logger.log('Updating booking in sheet...');
    const spreadsheet = SpreadsheetApp.openById(SHEET_ID);
    const sheet = spreadsheet.getSheetByName(SHEET_NAME);
    
    if (!sheet) {
      Logger.log('ERROR: Sheet not found: ' + SHEET_NAME);
      return;
    }
    
    // Find the booking by ID
    const dataRange = sheet.getDataRange();
    const values = dataRange.getValues();
    
    Logger.log('Searching for booking ID: ' + data.bookingId);
    
    for (let i = 1; i < values.length; i++) { // Start from 1 to skip header
      if (values[i][1] === data.bookingId) { // Column B is Booking ID
        const rowNumber = i + 1;
        Logger.log('Found booking at row: ' + rowNumber);
        
        // Update Status (Column K) to "Confirmed"
        const statusCell = sheet.getRange(rowNumber, 11);
        statusCell.setValue('Confirmed');
        statusCell.setBackground('#D4EDDA');
        statusCell.setFontColor('#155724');
        statusCell.setFontWeight('bold');
        statusCell.setHorizontalAlignment('center');
        
        // Update Assigned Cleaner (Column M)
        sheet.getRange(rowNumber, 13).setValue(data.cleanerName || '');
        
        // Update Notes (Column N)
        const timestamp = new Date();
        const formattedTime = Utilities.formatDate(timestamp, Session.getScriptTimeZone(), 'dd/MM/yyyy HH:mm:ss');
        sheet.getRange(rowNumber, 14).setValue('Cleaner assigned: ' + formattedTime);
        
        Logger.log('Booking updated successfully!');
        return;
      }
    }
    
    Logger.log('WARNING: Booking ID not found in sheet: ' + data.bookingId);
    
  } catch (error) {
    Logger.log('ERROR in updateBookingInSheet: ' + error.toString());
    throw error;
  }
}

/**
 * Create a new Bookings sheet with professional formatting
 */
function createBookingSheet(spreadsheet) {
  Logger.log('Creating new Bookings sheet with formatting...');
  
  const sheet = spreadsheet.insertSheet(SHEET_NAME);
  
  // Set up header row with all columns
  const headers = [
    'Timestamp',
    'Booking ID',
    'Customer Name',
    'Email',
    'Phone Number',
    'Date',
    'Time Slot',
    'Address',
    'Cleaner Preference',
    'Total Price',
    'Status',
    'Payment Receipt',
    'Assigned Cleaner',
    'Notes'
  ];
  
  // Add headers
  const headerRange = sheet.getRange(1, 1, 1, headers.length);
  headerRange.setValues([headers]);
  
  // Format header row - Professional style
  headerRange.setBackground('#B8956A');      // Brown brand color
  headerRange.setFontColor('#FFFFFF');       // White text
  headerRange.setFontWeight('bold');
  headerRange.setFontSize(11);
  headerRange.setHorizontalAlignment('center');
  headerRange.setVerticalAlignment('middle');
  headerRange.setWrap(true);
  
  // Add thick borders to header
  headerRange.setBorder(
    true, true, true, true, true, true,
    '#000000',
    SpreadsheetApp.BorderStyle.SOLID_MEDIUM
  );
  
  // Set row height for header
  sheet.setRowHeight(1, 40);
  
  // Set column widths for better readability
  sheet.setColumnWidth(1, 150);  // Timestamp
  sheet.setColumnWidth(2, 120);  // Booking ID
  sheet.setColumnWidth(3, 150);  // Customer Name
  sheet.setColumnWidth(4, 220);  // Email
  sheet.setColumnWidth(5, 120);  // Phone Number
  sheet.setColumnWidth(6, 100);  // Date
  sheet.setColumnWidth(7, 150);  // Time Slot
  sheet.setColumnWidth(8, 300);  // Address (wider for full addresses)
  sheet.setColumnWidth(9, 130);  // Cleaner Preference
  sheet.setColumnWidth(10, 90);  // Total Price
  sheet.setColumnWidth(11, 100); // Status
  sheet.setColumnWidth(12, 120); // Payment Receipt
  sheet.setColumnWidth(13, 150); // Assigned Cleaner
  sheet.setColumnWidth(14, 250); // Notes
  
  // Freeze header row
  sheet.setFrozenRows(1);
  
  Logger.log('Sheet created successfully!');
  Logger.log('IMPORTANT: Copy this Sheet ID and use it in your code:');
  Logger.log('Sheet ID: ' + spreadsheet.getId());
  
  return sheet;
}

// ===== MANUAL SETUP FUNCTION =====
// Run this function once to manually create the Bookings sheet with headers

/**
 * Manual function to create headers in Google Sheet
 * Run this once from Apps Script editor: Extensions > Apps Script > Select "setupBookingSheet" > Run
 */
function setupBookingSheet() {
  try {
    Logger.log('===== MANUAL SHEET SETUP =====');
    Logger.log('Opening spreadsheet: ' + SHEET_ID);
    
    const spreadsheet = SpreadsheetApp.openById(SHEET_ID);
    let sheet = spreadsheet.getSheetByName(SHEET_NAME);
    
    // Check if sheet already exists
    if (sheet) {
      Logger.log('⚠️ WARNING: Sheet "' + SHEET_NAME + '" already exists!');
      Logger.log('Delete it first or rename the existing sheet if you want to recreate it.');
      return;
    }
    
    // Create the sheet with headers
    Logger.log('Creating new sheet with headers...');
    sheet = createBookingSheet(spreadsheet);
    
    Logger.log('✅ SUCCESS! Booking sheet created with professional headers!');
    Logger.log('📊 Sheet URL: ' + spreadsheet.getUrl());
    Logger.log('');
    Logger.log('📋 Headers created:');
    Logger.log('  1. Timestamp');
    Logger.log('  2. Booking ID');
    Logger.log('  3. Customer Name');
    Logger.log('  4. Email');
    Logger.log('  5. Phone Number');
    Logger.log('  6. Date');
    Logger.log('  7. Time Slot');
    Logger.log('  8. Address');
    Logger.log('  9. Cleaner Preference');
    Logger.log(' 10. Total Price');
    Logger.log(' 11. Status');
    Logger.log(' 12. Payment Receipt');
    Logger.log(' 13. Assigned Cleaner');
    Logger.log(' 14. Notes');
    Logger.log('');
    Logger.log('🎨 Professional formatting applied:');
    Logger.log('  ✓ Brown header (#B8956A) with white text');
    Logger.log('  ✓ Thick black borders');
    Logger.log('  ✓ 40px row height');
    Logger.log('  ✓ Frozen header row');
    Logger.log('  ✓ Optimized column widths');
    Logger.log('');
    Logger.log('🚀 Ready to receive bookings!');
    
  } catch (error) {
    Logger.log('❌ ERROR: ' + error.toString());
    Logger.log('Make sure SHEET_ID is correct at the top of the file.');
  }
}
