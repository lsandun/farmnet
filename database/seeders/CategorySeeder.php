<?php

namespace Database\Seeders;

use App\Models\Category;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;
use Illuminate\Support\Str;

class CategorySeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $categories = [
            [
                'name' => 'Vegetables',
                'icon' => 'carrot',
                'children' => [
                    ['name' => 'Up Country Vegetables', 'icon' => 'mountain'],
                    ['name' => 'Low Country Vegetables', 'icon' => 'sun'],
                ]
            ],
            [
                'name' => 'Fruits',
                'icon' => 'apple-alt',
                'children' => [
                    ['name' => 'Banana', 'icon' => 'banana'],
                    ['name' => 'Papaya', 'icon' => 'leaf'],
                    ['name' => 'Mango', 'icon' => 'lemon'],
                ]
            ],
            [
                'name' => 'Spices',
                'icon' => 'pepper-hot',
                'children' => [
                    ['name' => 'Cinnamon', 'icon' => 'scroll'],
                    ['name' => 'Pepper', 'icon' => 'circle'],
                    ['name' => 'Cardamom', 'icon' => 'seedling'],
                ]
            ],
            [
                'name' => 'Grains',
                'icon' => 'wheat',
                'children' => [
                    ['name' => 'Paddy', 'icon' => 'spa'],
                    ['name' => 'Corn', 'icon' => 'corn'],
                ]
            ],
            [
                'name' => 'Export Crops',
                'icon' => 'ship',
                'children' => [
                    ['name' => 'Tea', 'icon' => 'mug-hot'],
                    ['name' => 'Rubber', 'icon' => 'tree'],
                    ['name' => 'Coconut', 'icon' => 'coconut'],
                ]
            ],
        ];

        foreach ($categories as $categoryData) {
            $parent = Category::updateOrCreate(
                ['slug' => Str::slug($categoryData['name'])],
                [
                    'name' => $categoryData['name'],
                    'icon' => $categoryData['icon'],
                    'parent_id' => null,
                ]
            );

            if (isset($categoryData['children'])) {
                foreach ($categoryData['children'] as $childData) {
                    Category::updateOrCreate(
                        ['slug' => Str::slug($childData['name'])],
                        [
                            'name' => $childData['name'],
                            'icon' => $childData['icon'],
                            'parent_id' => $parent->id,
                        ]
                    );
                }
            }
        }
    }
}
