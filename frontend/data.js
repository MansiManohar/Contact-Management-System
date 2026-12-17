// Benchmark dataset matching ADBMS MySQL Project (04_insert_data.sql)
const INITIAL_DATA = {
    organizations: [
        { organization_id: 1, organization_name: 'Apex Cloud Technologies', industry: 'Information Technology', city: 'San Francisco', state: 'California', country: 'USA' },
        { organization_id: 2, organization_name: 'Summit Financial Group', industry: 'Banking & Finance', city: 'New York', state: 'New York', country: 'USA' },
        { organization_id: 3, organization_name: 'BioHealth Therapeutics', industry: 'Healthcare & Biotech', city: 'Boston', state: 'Massachusetts', country: 'USA' },
        { organization_id: 4, organization_name: 'Vanguard Media Labs', industry: 'Digital Media', city: 'Los Angeles', state: 'California', country: 'USA' },
        { organization_id: 5, organization_name: 'NexGen Robotics', industry: 'Automation & AI', city: 'Austin', state: 'Texas', country: 'USA' },
        { organization_id: 6, organization_name: 'Quantum Dynamics Corp', industry: 'Cybersecurity', city: 'Seattle', state: 'Washington', country: 'USA' },
        { organization_id: 7, organization_name: 'OmniGlobal Logistics', industry: 'Supply Chain', city: 'Chicago', state: 'Illinois', country: 'USA' },
        { organization_id: 8, organization_name: 'Starlight Ventures', industry: 'Venture Capital', city: 'San Francisco', state: 'California', country: 'USA' },
        { organization_id: 9, organization_name: 'Horizon Renewable Energy', industry: 'CleanTech', city: 'Denver', state: 'Colorado', country: 'USA' },
        { organization_id: 10, organization_name: 'Pinnacle Legal Advisory', industry: 'Legal Services', city: 'Chicago', state: 'Illinois', country: 'USA' }
    ],
    contact_groups: [
        { group_id: 1, group_name: 'Executive Clients', description: 'C-suite executives, senior decision-makers, and key stakeholders' },
        { group_id: 2, group_name: 'Colleagues & Peers', description: 'Internal team members, former co-workers, and professional peers' },
        { group_id: 3, group_name: 'Strategic Partners', description: 'Vendors, technology integration partners, and alliance directors' },
        { group_id: 4, group_name: 'Family & Friends', description: 'Personal family contacts and personal acquaintances' },
        { group_id: 5, group_name: 'Investors & Advisors', description: 'Angel investors, venture capitalists, and board mentors' },
        { group_id: 6, group_name: 'Tech Community', description: 'Open-source contributors, conference speakers, and developers' }
    ],
    contacts: [
        {
            contact_id: 1, first_name: 'Alexander', last_name: 'Wright', date_of_birth: '1985-04-12', gender: 'M', job_title: 'Chief Executive Officer', organization_id: 1,
            phones: [{ phone_id: 1, phone_number: '+1-415-555-0101', phone_type: 'Work', is_primary: true }, { phone_id: 2, phone_number: '+1-415-555-0102', phone_type: 'Mobile', is_primary: false }],
            emails: [{ email_id: 1, email_address: 'alexander.wright@apexcloud.io', email_type: 'Work', is_primary: true }, { email_id: 2, email_address: 'alex.wright.personal@gmail.com', email_type: 'Personal', is_primary: false }],
            addresses: [{ address_id: 1, address_type: 'Home', house_no: '742', street: 'Montgomery Street', city: 'San Francisco', state: 'California', postal_code: '94111', country: 'USA' }],
            group_ids: [1, 5],
            notes: [{ note_id: 1, note_text: 'Lead sponsor on Q3 Cloud Migration initiative. Prefers morning check-ins.', created_at: '2024-02-01' }],
            interactions: [{ interaction_id: 1, interaction_type: 'Meeting', interaction_date: '2024-03-10 10:00', description: 'Quarterly strategic alignment on hybrid cloud infrastructure.' }]
        },
        {
            contact_id: 2, first_name: 'Elena', last_name: 'Rostova', date_of_birth: '1990-08-23', gender: 'F', job_title: 'Lead Software Architect', organization_id: 1,
            phones: [{ phone_id: 3, phone_number: '+1-415-555-0201', phone_type: 'Work', is_primary: true }],
            emails: [{ email_id: 3, email_address: 'elena.rostova@apexcloud.io', email_type: 'Work', is_primary: true }],
            addresses: [{ address_id: 2, address_type: 'Home', house_no: '58', street: 'Embarcadero Center', city: 'San Francisco', state: 'California', postal_code: '94105', country: 'USA' }],
            group_ids: [2, 6],
            notes: [{ note_id: 2, note_text: 'Key speaker at San Francisco Distributed Systems Summit.', created_at: '2024-02-15' }],
            interactions: [{ interaction_id: 2, interaction_type: 'Call', interaction_date: '2024-03-12 14:30', description: 'Technical architecture review of event-driven message bus.' }]
        },
        {
            contact_id: 3, first_name: 'Marcus', last_name: 'Chen', date_of_birth: '1982-11-05', gender: 'M', job_title: 'Managing Director', organization_id: 2,
            phones: [{ phone_id: 4, phone_number: '+1-212-555-0301', phone_type: 'Work', is_primary: true }, { phone_id: 5, phone_number: '+1-212-555-0302', phone_type: 'Mobile', is_primary: false }],
            emails: [{ email_id: 4, email_address: 'marcus.chen@summitfin.com', email_type: 'Work', is_primary: true }],
            addresses: [{ address_id: 3, address_type: 'Home', house_no: '450', street: 'Park Avenue', city: 'New York', state: 'New York', postal_code: '10022', country: 'USA' }],
            group_ids: [1, 5],
            notes: [{ note_id: 3, note_text: 'Managing private equity portfolio worth $250M.', created_at: '2024-03-01' }],
            interactions: [{ interaction_id: 3, interaction_type: 'Meeting', interaction_date: '2024-03-25 11:00', description: 'Investment committee portfolio review.' }]
        },
        {
            contact_id: 4, first_name: 'Sophia', last_name: 'Patel', date_of_birth: '1993-02-14', gender: 'F', job_title: 'Senior Risk Analyst', organization_id: 2,
            phones: [{ phone_id: 6, phone_number: '+1-212-555-0401', phone_type: 'Work', is_primary: true }],
            emails: [{ email_id: 5, email_address: 'sophia.patel@summitfin.com', email_type: 'Work', is_primary: true }],
            addresses: [{ address_id: 4, address_type: 'Home', house_no: '12', street: 'Battery Place', city: 'New York', state: 'New York', postal_code: '10004', country: 'USA' }],
            group_ids: [2],
            notes: [],
            interactions: [{ interaction_id: 4, interaction_type: 'Email', interaction_date: '2024-04-02 09:15', description: 'Sent compliance risk assessment documentation.' }]
        },
        {
            contact_id: 5, first_name: 'David', last_name: 'Kowalski', date_of_birth: '1978-06-30', gender: 'M', job_title: 'Chief Medical Officer', organization_id: 3,
            phones: [{ phone_id: 7, phone_number: '+1-617-555-0501', phone_type: 'Work', is_primary: true }],
            emails: [{ email_id: 6, email_address: 'david.kowalski@biohealth.org', email_type: 'Work', is_primary: true }],
            addresses: [{ address_id: 5, address_type: 'Work', house_no: '300', street: 'Longwood Avenue', city: 'Boston', state: 'Massachusetts', postal_code: '02115', country: 'USA' }],
            group_ids: [1, 3],
            notes: [{ note_id: 4, note_text: 'Oversees FDA Phase III clinical trial for immuno-oncology asset.', created_at: '2024-03-10' }],
            interactions: [{ interaction_id: 5, interaction_type: 'Video Conference', interaction_date: '2024-04-10 16:00', description: 'Clinical protocols review with scientific advisory board.' }]
        },
        {
            contact_id: 6, first_name: 'Olivia', last_name: 'Taylor', date_of_birth: '1995-12-01', gender: 'F', job_title: 'Clinical Research Associate', organization_id: 3,
            phones: [{ phone_id: 8, phone_number: '+1-617-555-0601', phone_type: 'Mobile', is_primary: true }],
            emails: [{ email_id: 7, email_address: 'olivia.taylor@biohealth.org', email_type: 'Work', is_primary: true }],
            addresses: [{ address_id: 6, address_type: 'Home', house_no: '85', street: 'Commonwealth Avenue', city: 'Boston', state: 'Massachusetts', postal_code: '02116', country: 'USA' }],
            group_ids: [2],
            notes: [],
            interactions: []
        },
        {
            contact_id: 7, first_name: 'Lucas', last_name: 'Moretti', date_of_birth: '1988-03-19', gender: 'M', job_title: 'Creative Director', organization_id: 4,
            phones: [{ phone_id: 9, phone_number: '+1-310-555-0701', phone_type: 'Work', is_primary: true }],
            emails: [{ email_id: 8, email_address: 'lucas.moretti@vanguardmedia.com', email_type: 'Work', is_primary: true }],
            addresses: [{ address_id: 7, address_type: 'Work', house_no: '9000', street: 'Sunset Boulevard', city: 'Los Angeles', state: 'California', postal_code: '90069', country: 'USA' }],
            group_ids: [2, 3],
            notes: [{ note_id: 5, note_text: 'Led award-winning Cannes Lions interactive campaign.', created_at: '2024-03-18' }],
            interactions: [{ interaction_id: 6, interaction_type: 'Meeting', interaction_date: '2024-04-18 13:00', description: 'Brand identity refresh and video reel review.' }]
        },
        {
            contact_id: 8, first_name: 'Amara', last_name: 'Okafor', date_of_birth: '1991-07-08', gender: 'F', job_title: 'VP of AI Research', organization_id: 5,
            phones: [{ phone_id: 10, phone_number: '+1-512-555-0801', phone_type: 'Work', is_primary: true }, { phone_id: 11, phone_number: '+1-512-555-0802', phone_type: 'Mobile', is_primary: false }],
            emails: [{ email_id: 9, email_address: 'amara.okafor@nexgenrobotics.ai', email_type: 'Work', is_primary: true }],
            addresses: [{ address_id: 8, address_type: 'Work', house_no: '1100', street: 'Congress Avenue', city: 'Austin', state: 'Texas', postal_code: '78701', country: 'USA' }],
            group_ids: [1, 6],
            notes: [{ note_id: 6, note_text: 'Authored foundational papers on reinforcement learning in robotics.', created_at: '2024-04-05' }],
            interactions: [{ interaction_id: 7, interaction_type: 'Call', interaction_date: '2024-04-25 15:30', description: 'Discussed joint compute cluster requirements.' }]
        },
        {
            contact_id: 9, first_name: 'Ethan', last_name: 'Harper', date_of_birth: '1986-09-27', gender: 'M', job_title: 'Senior Robotics Engineer', organization_id: 5,
            phones: [{ phone_id: 12, phone_number: '+1-512-555-0901', phone_type: 'Mobile', is_primary: true }],
            emails: [{ email_id: 10, email_address: 'ethan.harper@nexgenrobotics.ai', email_type: 'Work', is_primary: true }],
            addresses: [{ address_id: 9, address_type: 'Home', house_no: '420', street: 'South Congress', city: 'Austin', state: 'Texas', postal_code: '78704', country: 'USA' }],
            group_ids: [2, 6],
            notes: [],
            interactions: []
        },
        {
            contact_id: 10, first_name: 'Isabella', last_name: 'Garcia', date_of_birth: '1994-05-16', gender: 'F', job_title: 'Principal Security Analyst', organization_id: 6,
            phones: [{ phone_id: 13, phone_number: '+1-206-555-1001', phone_type: 'Work', is_primary: true }],
            emails: [{ email_id: 11, email_address: 'isabella.garcia@quantumdynamics.com', email_type: 'Work', is_primary: true }],
            addresses: [{ address_id: 10, address_type: 'Work', house_no: '1201', street: 'Third Avenue', city: 'Seattle', state: 'Washington', postal_code: '98101', country: 'USA' }],
            group_ids: [2, 6],
            notes: [{ note_id: 7, note_text: 'Zero Trust architecture certified auditor.', created_at: '2024-04-12' }],
            interactions: [{ interaction_id: 8, interaction_type: 'Message', interaction_date: '2024-05-02 11:20', description: 'Confirmed SOC2 type II audit timeline.' }]
        },
        {
            contact_id: 11, first_name: 'Nathan', last_name: 'Vanderbilt', date_of_birth: '1980-01-22', gender: 'M', job_title: 'Chief Information Security Officer', organization_id: 6,
            phones: [{ phone_id: 14, phone_number: '+1-206-555-1101', phone_type: 'Work', is_primary: true }],
            emails: [{ email_id: 12, email_address: 'nathan.vanderbilt@quantumdynamics.com', email_type: 'Work', is_primary: true }],
            addresses: [{ address_id: 11, address_type: 'Home', house_no: '250', street: 'Olympic Way', city: 'Seattle', state: 'Washington', postal_code: '98109', country: 'USA' }],
            group_ids: [1, 3],
            notes: [],
            interactions: [{ interaction_id: 9, interaction_type: 'Video Conference', interaction_date: '2024-05-15 14:00', description: 'Enterprise cybersecurity posture assessment.' }]
        },
        {
            contact_id: 12, first_name: 'Charlotte', last_name: 'Dubois', date_of_birth: '1989-10-11', gender: 'F', job_title: 'Global Logistics Manager', organization_id: 7,
            phones: [{ phone_id: 16, phone_number: '+1-312-555-1201', phone_type: 'Work', is_primary: true }],
            emails: [{ email_id: 13, email_address: 'charlotte.dubois@omniglobal.com', email_type: 'Work', is_primary: true }],
            addresses: [{ address_id: 12, address_type: 'Work', house_no: '233', street: 'South Wacker Drive', city: 'Chicago', state: 'Illinois', postal_code: '60606', country: 'USA' }],
            group_ids: [2, 3],
            notes: [{ note_id: 8, note_text: 'Manages trans-Pacific maritime freight routes.', created_at: '2024-05-01' }],
            interactions: []
        },
        {
            contact_id: 13, first_name: 'Liam', last_name: "O'Connor", date_of_birth: '1992-04-03', gender: 'M', job_title: 'Operations Specialist', organization_id: 7,
            phones: [{ phone_id: 17, phone_number: '+1-312-555-1301', phone_type: 'Mobile', is_primary: true }],
            emails: [{ email_id: 14, email_address: 'liam.oconnor@omniglobal.com', email_type: 'Work', is_primary: true }],
            addresses: [{ address_id: 13, address_type: 'Home', house_no: '150', street: 'North Michigan Avenue', city: 'Chicago', state: 'Illinois', postal_code: '60601', country: 'USA' }],
            group_ids: [2],
            notes: [],
            interactions: []
        },
        {
            contact_id: 14, first_name: 'Victoria', last_name: 'Sterling', date_of_birth: '1984-12-18', gender: 'F', job_title: 'General Partner', organization_id: 8,
            phones: [{ phone_id: 18, phone_number: '+1-415-555-1401', phone_type: 'Work', is_primary: true }, { phone_id: 19, phone_number: '+1-415-555-1402', phone_type: 'Mobile', is_primary: false }],
            emails: [{ email_id: 15, email_address: 'victoria@starlightvc.com', email_type: 'Work', is_primary: true }],
            addresses: [{ address_id: 14, address_type: 'Work', house_no: '555', street: 'California Street', city: 'San Francisco', state: 'California', postal_code: '94104', country: 'USA' }],
            group_ids: [1, 5],
            notes: [{ note_id: 9, note_text: 'Lead investor for Series B funding discussions.', created_at: '2024-05-10' }],
            interactions: [{ interaction_id: 10, interaction_type: 'Meeting', interaction_date: '2024-05-22 10:30', description: 'Series B term sheet review and board seat allocation.' }]
        },
        {
            contact_id: 15, first_name: 'Benjamin', last_name: 'Hayes', date_of_birth: '1996-08-09', gender: 'M', job_title: 'Investment Associate', organization_id: 8,
            phones: [{ phone_id: 20, phone_number: '+1-415-555-1501', phone_type: 'Mobile', is_primary: true }],
            emails: [{ email_id: 16, email_address: 'ben.hayes@starlightvc.com', email_type: 'Work', is_primary: true }],
            addresses: [{ address_id: 15, address_type: 'Home', house_no: '88', street: 'Colin P Kelly Jr St', city: 'San Francisco', state: 'California', postal_code: '94107', country: 'USA' }],
            group_ids: [2, 5],
            notes: [],
            interactions: []
        },
        {
            contact_id: 16, first_name: 'Grace', last_name: 'Abernathy', date_of_birth: '1987-05-29', gender: 'F', job_title: 'VP Sustainability', organization_id: 9,
            phones: [{ phone_id: 21, phone_number: '+1-303-555-1601', phone_type: 'Work', is_primary: true }],
            emails: [{ email_id: 17, email_address: 'grace.abernathy@horizonenergy.com', email_type: 'Work', is_primary: true }],
            addresses: [{ address_id: 16, address_type: 'Work', house_no: '1801', street: 'California Street', city: 'Denver', state: 'Colorado', postal_code: '80202', country: 'USA' }],
            group_ids: [1, 3],
            notes: [{ note_id: 10, note_text: 'Spearheading 500MW solar grid interconnect project in Nevada.', created_at: '2024-05-18' }],
            interactions: [{ interaction_id: 11, interaction_type: 'Call', interaction_date: '2024-06-01 11:00', description: 'Carbon offset metrics and ESG certification.' }]
        },
        {
            contact_id: 17, first_name: 'Samuel', last_name: 'Kim', date_of_birth: '1993-09-14', gender: 'M', job_title: 'Senior Legal Counsel', organization_id: 10,
            phones: [{ phone_id: 22, phone_number: '+1-312-555-1701', phone_type: 'Work', is_primary: true }],
            emails: [{ email_id: 18, email_address: 'samuel.kim@pinnaclelegal.com', email_type: 'Work', is_primary: true }],
            addresses: [{ address_id: 17, address_type: 'Work', house_no: '190', street: 'South LaSalle Street', city: 'Chicago', state: 'Illinois', postal_code: '60603', country: 'USA' }],
            group_ids: [2, 3],
            notes: [],
            interactions: []
        },
        {
            contact_id: 18, first_name: 'Zoe', last_name: 'Martinez', date_of_birth: '1991-01-25', gender: 'F', job_title: 'Compliance Director', organization_id: 10,
            phones: [{ phone_id: 23, phone_number: '+1-312-555-1801', phone_type: 'Work', is_primary: true }],
            emails: [{ email_id: 19, email_address: 'zoe.martinez@pinnaclelegal.com', email_type: 'Work', is_primary: true }],
            addresses: [{ address_id: 18, address_type: 'Home', house_no: '330', street: 'North Wabash Avenue', city: 'Chicago', state: 'Illinois', postal_code: '60611', country: 'USA' }],
            group_ids: [1, 2],
            notes: [],
            interactions: [{ interaction_id: 12, interaction_type: 'Meeting', interaction_date: '2024-06-10 15:00', description: 'Cross-border data privacy compliance review (GDPR / CCPA).' }]
        },
        {
            contact_id: 19, first_name: 'Julian', last_name: 'Brooks', date_of_birth: '1983-07-04', gender: 'M', job_title: 'Independent Tech Consultant', organization_id: null,
            phones: [{ phone_id: 24, phone_number: '+1-555-019-9001', phone_type: 'Mobile', is_primary: true }],
            emails: [{ email_id: 20, email_address: 'julian.brooks.consulting@outlook.com', email_type: 'Work', is_primary: true }],
            addresses: [{ address_id: 19, address_type: 'Home', house_no: '1400', street: 'Market Street', city: 'Denver', state: 'Colorado', postal_code: '80202', country: 'USA' }],
            group_ids: [3, 6],
            notes: [{ note_id: 11, note_text: 'Advises on legacy mainframe-to-cloud modernization.', created_at: '2024-06-15' }],
            interactions: []
        },
        {
            contact_id: 20, first_name: 'Maya', last_name: 'Lin', date_of_birth: '1997-11-20', gender: 'F', job_title: 'Freelance UX Designer', organization_id: null,
            phones: [{ phone_id: 25, phone_number: '+1-555-020-9002', phone_type: 'Mobile', is_primary: true }],
            emails: [{ email_id: 21, email_address: 'maya.lin.design@gmail.com', email_type: 'Work', is_primary: true }],
            addresses: [{ address_id: 20, address_type: 'Home', house_no: '22', street: 'Greenwich Street', city: 'New York', state: 'New York', postal_code: '10013', country: 'USA' }],
            group_ids: [4, 6],
            notes: [],
            interactions: [{ interaction_id: 13, interaction_type: 'Call', interaction_date: '2024-06-25 10:00', description: 'User testing feedback synthesis for mobile design system.' }]
        },
        {
            contact_id: 21, first_name: 'Gabriel', last_name: 'Santos', date_of_birth: '1985-02-17', gender: 'M', job_title: 'Angel Investor & Advisor', organization_id: null,
            phones: [{ phone_id: 26, phone_number: '+1-555-021-9003', phone_type: 'Mobile', is_primary: true }],
            emails: [{ email_id: 22, email_address: 'gabriel.santos.angel@venturenet.com', email_type: 'Work', is_primary: true }],
            addresses: [],
            group_ids: [1, 5],
            notes: [{ note_id: 12, note_text: 'Syndicate lead for early-stage B2B SaaS startups.', created_at: '2024-06-28' }],
            interactions: [{ interaction_id: 14, interaction_type: 'Meeting', interaction_date: '2024-07-02 12:00', description: 'Angel syndicate demo day presentations.' }]
        },
        {
            contact_id: 22, first_name: 'Hannah', last_name: 'Schmidt', date_of_birth: '1994-06-28', gender: 'F', job_title: 'Data Science Researcher', organization_id: 1,
            phones: [{ phone_id: 27, phone_number: '+1-415-555-2201', phone_type: 'Work', is_primary: true }],
            emails: [{ email_id: 23, email_address: 'hannah.schmidt@apexcloud.io', email_type: 'Work', is_primary: true }],
            addresses: [],
            group_ids: [2, 6],
            notes: [],
            interactions: []
        },
        {
            contact_id: 23, first_name: 'Daniel', last_name: 'Foster', date_of_birth: '1990-10-05', gender: 'M', job_title: 'DevOps Team Lead', organization_id: 1,
            phones: [{ phone_id: 28, phone_number: '+1-415-555-2301', phone_type: 'Work', is_primary: true }],
            emails: [{ email_id: 24, email_address: 'daniel.foster@apexcloud.io', email_type: 'Work', is_primary: true }],
            addresses: [],
            group_ids: [2, 6],
            notes: [],
            interactions: []
        },
        {
            contact_id: 24, first_name: 'Christopher', last_name: 'Bell', date_of_birth: '1981-03-15', gender: 'M', job_title: 'Contract Auditor', organization_id: null,
            phones: [],
            emails: [{ email_id: 25, email_address: 'chris.bell.audit@gmail.com', email_type: 'Work', is_primary: true }],
            addresses: [],
            group_ids: [],
            notes: [{ note_id: 13, note_text: 'Independent auditor for vendor contracts.', created_at: '2024-07-16' }],
            interactions: []
        },
        {
            contact_id: 25, first_name: 'Rachel', last_name: 'Green', date_of_birth: '1992-05-05', gender: 'F', job_title: 'Brand Ambassador', organization_id: 4,
            phones: [{ phone_id: 29, phone_number: '+1-310-555-2501', phone_type: 'Mobile', is_primary: true }],
            emails: [],
            addresses: [],
            group_ids: [4],
            notes: [],
            interactions: [{ interaction_id: 15, interaction_type: 'Call', interaction_date: '2024-07-22 16:30', description: 'Social media sponsorship discussion.' }]
        }
    ]
};
