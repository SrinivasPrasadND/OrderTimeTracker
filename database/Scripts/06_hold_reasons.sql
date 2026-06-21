-- 06_hold_reasons.sql
-- Creates the HoldReasons lookup table and seeds 20 standard reasons.

CREATE TABLE HoldReasons (
    HoldReasonID  INT           PRIMARY KEY IDENTITY(1,1),
    Name          NVARCHAR(150) NOT NULL,
    Description   NVARCHAR(500) NULL,
    IsActive      BIT           NOT NULL DEFAULT 1,
    CreatedAt     DATETIME2     NOT NULL DEFAULT GETUTCDATE()
);

INSERT INTO HoldReasons (Name, Description) VALUES
('No Contact Available',                 'All follow-up attempts exhausted; no reachable contact for this order. AE has been requested to provide alternate contact details.'),
('Awaiting Alternate Contact',           'AE has been contacted to supply updated or alternate client contact information.'),
('Client Unresponsive',                  'Client has not responded after three follow-up attempts. Order marked Tentative prior to hold.'),
('Client Requested Callback',            'Client acknowledged contact but requested a callback on a date yet to be confirmed.'),
('Contact Details Under Verification',   'Provided contact details could not be verified; awaiting confirmation before proceeding.'),
('Site Under Construction',              'Site visit cannot be conducted as the premises are currently under construction.'),
('Site Access Restricted',               'Access to the site has been denied or restricted by the client or a third party.'),
('Site Not Ready for Inspection',        'Site conditions do not meet the requirements for a visit or inspection at this time.'),
('Access Permit Pending',                'Required access permit or entry clearance has not yet been issued.'),
('Awaiting Documents from Client',       'Order cannot progress until outstanding documentation is received from the client.'),
('Client Requested Postponement',        'Client has explicitly asked to postpone the order with no confirmed new date.'),
('Awaiting Scheduled Date Confirmation', 'A visit has been discussed but the client has not yet confirmed the scheduled date.'),
('Client Rescheduling',                  'Client is in the process of rescheduling; new date has not been provided.'),
('Resource Unavailable',                 'Internal resource required to complete this order is currently unavailable.'),
('Field Engineer Unavailable',           'The assigned Field Engineer is unavailable for the required period.'),
('Pending Management Approval',          'Order progression requires management sign-off which has not yet been received.'),
('Duplicate Order Under Review',         'A potential duplicate has been identified; order is on hold pending review and resolution.'),
('Awaiting Third-Party Clearance',       'A required third-party sign-off, permit, or inspection has not yet been completed.'),
('Regulatory Approval Pending',          'Relevant regulatory or compliance approval is outstanding before the order can proceed.'),
('Insurance Documentation Outstanding', 'Required insurance certificates or policy documents have not been received from the client.');
