//
//  ExploreViewModel.swift
//  Renew-U
//
//  Created by Fred Dongho on 6/12/25.
//

import Foundation
import SwiftUI

@MainActor
class ExploreViewModel: ObservableObject {
    @Published var selectedTheme: String? = nil
    @Published var searchText = ""
    @Published var showingVerseModal = false
    @Published var selectedVerse: BibleVerse? = nil

    let scriptureThemes = [
        "Faith and Trust",
        "Prayer and Communication",
        "Love and Relationships",
        "Wisdom and Understanding",
        "Peace and Comfort",
        "Strength and Courage",
        "Hope and Encouragement",
        "Forgiveness and Mercy",
        "God's Promises",
        "Salvation and Eternal Life",
        "The Holy Spirit's Work",
        "The Bible and God's Word",
        "The Church and Fellowship",
        "Healing and Restoration",
        "Patience and Perseverance",
        "Contentment and Gratitude",
        "The Second Coming"
    ]

    var filteredThemes: [String] {
        if searchText.isEmpty {
            return scriptureThemes
        } else {
            return scriptureThemes.filter { $0.localizedCaseInsensitiveContains(searchText) }
        }
    }

    let versesByTheme: [String: [BibleVerse]] = [
        "Faith and Trust": [
            BibleVerse(text: "Without faith it is impossible to please God, because anyone who comes to him must believe that he exists and that he rewards those who earnestly seek him.", reference: "Hebrews 11:6", book: "Hebrews"),
            BibleVerse(text: "Trust in the Lord with all your heart and lean not on your own understanding; in all your ways submit to him, and he will make your paths straight.", reference: "Proverbs 3:5-6", book: "Proverbs"),
            BibleVerse(text: "Now faith is confidence in what we hope for and assurance about what we do not see.", reference: "Hebrews 11:1", book: "Hebrews")
        ],
        "Prayer and Communication": [
            BibleVerse(text: "Do not be anxious about anything, but in every situation, by prayer and petition, with thanksgiving, present your requests to God.", reference: "Philippians 4:6", book: "Philippians"),
            BibleVerse(text: "The prayer of a righteous person is powerful and effective.", reference: "James 5:16", book: "James"),
            BibleVerse(text: "This is the confidence we have in approaching God: that if we ask anything according to his will, he hears us.", reference: "1 John 5:14", book: "1 John")
        ],
        "Love and Relationships": [
            BibleVerse(text: "Love the Lord your God with all your heart and with all your soul and with all your mind.", reference: "Matthew 22:37", book: "Matthew"),
            BibleVerse(text: "Love your neighbor as yourself.", reference: "Matthew 22:39", book: "Matthew"),
            BibleVerse(text: "Above all, love each other deeply, because love covers over a multitude of sins.", reference: "1 Peter 4:8", book: "1 Peter")
        ],
        "Peace and Comfort": [
            BibleVerse(text: "Peace I leave with you; my peace I give you. I do not give to you as the world gives. Do not let your hearts be troubled and do not be afraid.", reference: "John 14:27", book: "John"),
            BibleVerse(text: "Cast all your anxiety on him because he cares for you.", reference: "1 Peter 5:7", book: "1 Peter"),
            BibleVerse(text: "The Lord is close to the brokenhearted and saves those who are crushed in spirit.", reference: "Psalm 34:18", book: "Psalms")
        ],
        "Strength and Courage": [
            BibleVerse(text: "Be strong and courageous. Do not be afraid; do not be discouraged, for the Lord your God will be with you wherever you go.", reference: "Joshua 1:9", book: "Joshua"),
            BibleVerse(text: "I can do all this through him who gives me strength.", reference: "Philippians 4:13", book: "Philippians"),
            BibleVerse(text: "But those who hope in the Lord will renew their strength. They will soar on wings like eagles; they will run and not grow weary, they will walk and not be faint.", reference: "Isaiah 40:31", book: "Isaiah")
        ],
        "Hope and Encouragement": [
            BibleVerse(text: "For I know the plans I have for you, declares the Lord, plans to prosper you and not to harm you, plans to give you hope and a future.", reference: "Jeremiah 29:11", book: "Jeremiah"),
            BibleVerse(text: "May the God of hope fill you with all joy and peace as you trust in him, so that you may overflow with hope by the power of the Holy Spirit.", reference: "Romans 15:13", book: "Romans"),
            BibleVerse(text: "And we know that in all things God works for the good of those who love him, who have been called according to his purpose.", reference: "Romans 8:28", book: "Romans")
        ],
        "Forgiveness and Mercy": [
            BibleVerse(text: "If we confess our sins, he is faithful and just and will forgive us our sins and purify us from all unrighteousness.", reference: "1 John 1:9", book: "1 John"),
            BibleVerse(text: "Bear with each other and forgive one another if any of you has a grievance against someone. Forgive as the Lord forgave you.", reference: "Colossians 3:13", book: "Colossians"),
            BibleVerse(text: "The Lord is compassionate and gracious, slow to anger, abounding in love.", reference: "Psalm 103:8", book: "Psalms")
        ],
        "God's Promises": [
            BibleVerse(text: "For no matter how many promises God has made, they are 'Yes' in Christ. And so through him the 'Amen' is spoken by us to the glory of God.", reference: "2 Corinthians 1:20", book: "2 Corinthians"),
            BibleVerse(text: "The Lord is not slow in keeping his promise, as some understand slowness. Instead he is patient with you, not wanting anyone to perish, but everyone to come to repentance.", reference: "2 Peter 3:9", book: "2 Peter"),
            BibleVerse(text: "And my God will meet all your needs according to the riches of his glory in Christ Jesus.", reference: "Philippians 4:19", book: "Philippians")
        ],
        "Salvation and Eternal Life": [
            BibleVerse(text: "For God so loved the world that he gave his one and only Son, that whoever believes in him shall not perish but have eternal life.", reference: "John 3:16", book: "John"),
            BibleVerse(text: "For it is by grace you have been saved, through faith—and this is not from yourselves, it is the gift of God—not by works, so that no one can boast.", reference: "Ephesians 2:8-9", book: "Ephesians"),
            BibleVerse(text: "Jesus answered, 'I am the way and the truth and the life. No one comes to the Father except through me.'", reference: "John 14:6", book: "John")
        ]
        // Add more themes as needed...
    ]

    func selectVerse(_ verse: BibleVerse) {
        selectedVerse = verse
        showingVerseModal = true
    }
}
